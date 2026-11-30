import { GetParameterCommand } from '@aws-sdk/client-ssm';
import { afterEach, describe, expect, it, vi } from 'vitest';

import { buildDependencies, createHandler, handleRequest } from '../src/app';
import type { Dependencies, IncomingEvent } from '../src/dependencies';
import { EtagCache } from '../src/github/etag_cache';
import { githubResponse, header, readJson } from './response';

const token = 'ghp_super_secret_token_value';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('routes', () => {
  it('answers health without calling GitHub or SSM', async () => {
    const dependencies = fakeDependencies();
    const outcome = await handleRequest(get('/health'), dependencies);

    expect(readJson(outcome.response)).toEqual({ status: 'ok' });
    expect(header(outcome.response, 'cache-control')).toBe('no-store');
    expect(header(outcome.response, 'content-type')).toBe('application/json');
    expect(vi.mocked(dependencies.fetch)).not.toHaveBeenCalled();
    expect(vi.mocked(dependencies.loadToken)).not.toHaveBeenCalled();
    expect(outcome).toMatchObject({ route: 'health', status: 200 });
  });

  it('returns the handler response for lambda', async () => {
    const handle = createHandler(fakeDependencies());
    const result = await handle(get('/health'));
    expect(readJson(result)).toEqual({ status: 'ok' });
  });

  it('rejects an event with no method or path', async () => {
    const outcome = await handleRequest({}, fakeDependencies());
    expect(outcome.status).toBe(404);
  });

  it('rejects an unknown path or method', async () => {
    const dependencies = fakeDependencies();
    expect((await handleRequest(get('/nope'), dependencies)).status).toBe(404);
    expect((await handleRequest(post('/health'), dependencies)).status).toBe(404);
    expect(vi.mocked(dependencies.fetch)).not.toHaveBeenCalled();
  });
});

describe('users', () => {
  it('trims the page and forwards only a valid since', async () => {
    const fetchMock = vi.fn<typeof fetch>(async (input, init) => {
      expect(String(input)).toBe('https://api.github.com/users?since=5');
      expect(new Headers(init?.headers).get('authorization')).toBe(`Bearer ${token}`);
      expect(new Headers(init?.headers).get('accept')).toBe('application/vnd.github+json');
      expect(new Headers(init?.headers).get('x-github-api-version')).toBe('2026-03-10');
      expect(init?.redirect).toBe('manual');
      return githubResponse(
        200,
        [{ id: 1, login: 'octocat', avatar_url: 'https://example.com/a', token }],
        { link: '<https://api.github.com/users?since=9>; rel="next"', etag: 'users-1' },
      );
    });
    const logs: string[] = [];
    const outcome = await handleRequest(
      get('/users', { since: '5', login: 'hidden-query' }),
      fakeDependencies({
        fetch: fetchMock,
        log: (event) => logs.push(JSON.stringify(event)),
      }),
    );

    expect(readJson(outcome.response)).toEqual({
      users: [{ id: 1, login: 'octocat', avatar_url: 'https://example.com/a' }],
      next_since: 9,
    });
    expect(logs.join('')).not.toContain('hidden-query');
    expect(logs.join('')).not.toContain(token);
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('does not call GitHub when since is invalid', async () => {
    const dependencies = fakeDependencies();
    const outcome = await handleRequest(get('/users', { since: '-1' }), dependencies);
    expect(outcome.status).toBe(400);
    expect(readJson(outcome.response)).toEqual({ error: 'invalid_request' });
    expect(vi.mocked(dependencies.fetch)).not.toHaveBeenCalled();
    expect(vi.mocked(dependencies.loadToken)).not.toHaveBeenCalled();
  });

  it('serves the cached trimmed page on 304', async () => {
    const fetchMock = vi.fn<typeof fetch>(async (_input, init) => {
      const etag = new Headers(init?.headers).get('if-none-match');
      if (etag === 'users-1') {
        return githubResponse(304, null);
      }
      return githubResponse(
        200,
        [{ id: 1, login: 'octocat', avatar_url: 'https://example.com/a', extra: true }],
        { etag: 'users-1' },
      );
    });
    const dependencies = fakeDependencies({ fetch: fetchMock });

    await handleRequest(get('/users'), dependencies);
    const cached = await handleRequest(get('/users'), dependencies);

    expect(readJson(cached.response)).toEqual({
      users: [{ id: 1, login: 'octocat', avatar_url: 'https://example.com/a' }],
      next_since: null,
    });
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it('turns a GitHub rate limit into 429 and copies only those headers', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () =>
      githubResponse(403, { message: 'slow down', token }, {
        'x-ratelimit-remaining': '0',
        'x-ratelimit-reset': '1700000000',
        'retry-after': '60',
        'x-github-request-id': 'should-not-pass',
      }),
    );
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));

    expect(outcome.status).toBe(429);
    expect(readJson(outcome.response)).toEqual({ error: 'rate_limited' });
    expect(header(outcome.response, 'x-ratelimit-remaining')).toBe('0');
    expect(header(outcome.response, 'x-ratelimit-reset')).toBe('1700000000');
    expect(header(outcome.response, 'retry-after')).toBe('60');
    expect(header(outcome.response, 'x-github-request-id')).toBeUndefined();
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('returns 404 when GitHub returns 404', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () =>
      githubResponse(404, { message: 'missing', token }),
    );
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(404);
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('returns 502 when GitHub returns a page that is not a list', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => githubResponse(200, { users: [] }));
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
  });

  it('returns 502 when GitHub returns invalid JSON', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => new Response('not-json', { status: 200 }));
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
  });

  it('returns 502 for a 403 that is not a rate limit', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () =>
      githubResponse(403, { message: 'forbidden' }, { 'x-ratelimit-remaining': '10' }),
    );
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
  });

  it('returns 502 for a 304 when nothing is cached', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => githubResponse(304, null));
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
  });

  it('still answers when the unused GitHub body cannot be cancelled', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => {
      const response = githubResponse(404, { message: 'missing' });
      vi.spyOn(response.body as ReadableStream<Uint8Array>, 'cancel').mockRejectedValue(
        new Error('cancel failed'),
      );
      return response;
    });
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(404);
  });

  it('turns a timeout into 502', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () => {
      throw new DOMException('The operation was aborted', 'TimeoutError');
    });
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
    expect(readJson(outcome.response)).toEqual({ error: 'upstream_failure' });
  });

  it('turns a redirect into 502 and does not follow it', async () => {
    const fetchMock = vi.fn<typeof fetch>(async () =>
      githubResponse(302, null, { location: 'https://evil.example/steal' }),
    );
    const outcome = await handleRequest(get('/users'), fakeDependencies({ fetch: fetchMock }));
    expect(outcome.status).toBe(502);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(JSON.stringify(outcome.response)).not.toContain('evil.example');
  });
});

describe('profile', () => {
  it('loads the user and the repositories together and trims both', async () => {
    let pending = 0;
    let release: () => void = () => {};
    const opened = new Promise<void>((resolve) => {
      release = resolve;
    });
    const fetchMock = vi.fn<typeof fetch>(async (input) => {
      pending += 1;
      if (pending === 2) {
        release();
      }
      await opened;
      const url = String(input);
      if (url.includes('/repos?')) {
        expect(url).toContain('per_page=100');
        expect(url).toContain('sort=updated');
        return githubResponse(200, [
          {
            id: 9,
            name: 'hello',
            description: 'Hi',
            language: 'Dart',
            stargazers_count: 1,
            updated_at: '2026-01-02T00:00:00Z',
            fork: false,
            html_url: 'https://github.com/octocat/hello',
            token,
          },
        ]);
      }
      return githubResponse(200, {
        login: 'octocat',
        name: 'Octo',
        avatar_url: 'https://example.com/a',
        bio: 'Hi',
        followers: 2,
        following: 3,
        public_repos: 4,
        token,
      });
    });

    const outcome = await Promise.race([
      handleRequest(get('/users/octocat/profile'), fakeDependencies({ fetch: fetchMock })),
      rejectAfter(500),
    ]);

    expect(pending).toBe(2);
    expect(outcome.status).toBe(200);
    expect(outcome.login).toBe('octocat');
    expect(JSON.stringify(outcome.response)).not.toContain(token);
    const body = readJson(outcome.response) as {
      profile: { login: string };
      repositories: { name: string }[];
    };
    expect(body.profile.login).toBe('octocat');
    expect(body.repositories.map((repository) => repository.name)).toEqual(['hello']);
  });

  it('does not leak a token when the profile cannot load it', async () => {
    const logs: string[] = [];
    const outcome = await handleRequest(
      get('/users/octocat/profile'),
      fakeDependencies({
        loadToken: async () => {
          throw new Error(token);
        },
        log: (event) => logs.push(JSON.stringify(event)),
      }),
    );
    expect(outcome.status).toBe(502);
    expect(logs.join('')).toContain('"login":"octocat"');
    expect(logs.join('')).not.toContain(token);
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('rejects an invalid login before calling GitHub', async () => {
    const dependencies = fakeDependencies();
    const outcome = await handleRequest(get('/users/-nope/profile'), dependencies);
    expect(outcome.status).toBe(400);
    expect(vi.mocked(dependencies.loadToken)).not.toHaveBeenCalled();
  });

  it('returns 404 when GitHub does not know the user', async () => {
    const fetchMock = vi.fn<typeof fetch>(async (input) => {
      const url = String(input);
      if (url.includes('/repos?')) {
        return githubResponse(200, []);
      }
      return githubResponse(404, { message: 'not found', token });
    });
    const outcome = await handleRequest(
      get('/users/octocat/profile'),
      fakeDependencies({ fetch: fetchMock }),
    );
    expect(outcome.status).toBe(404);
    expect(readJson(outcome.response)).toEqual({ error: 'not_found' });
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('returns 502 when a profile call fails upstream', async () => {
    const fetchMock = vi.fn<typeof fetch>(async (input) => {
      if (String(input).includes('/repos?')) {
        return githubResponse(500, { message: token });
      }
      return githubResponse(200, {
        login: 'octocat',
        name: null,
        avatar_url: 'https://example.com/a',
        bio: null,
        followers: 1,
        following: 1,
        public_repos: 1,
      });
    });
    const outcome = await handleRequest(
      get('/users/octocat/profile'),
      fakeDependencies({ fetch: fetchMock }),
    );
    expect(outcome.status).toBe(502);
    expect(JSON.stringify(outcome.response)).not.toContain(token);
  });

  it('prefers a rate limit over a not-found from the other call', async () => {
    const fetchMock = vi.fn<typeof fetch>(async (input) => {
      if (String(input).includes('/repos?')) {
        return githubResponse(404, { message: 'missing' });
      }
      return githubResponse(429, { message: token }, { 'retry-after': '30' });
    });
    const outcome = await handleRequest(
      get('/users/octocat/profile'),
      fakeDependencies({ fetch: fetchMock }),
    );
    expect(outcome.status).toBe(429);
    expect(header(outcome.response, 'retry-after')).toBe('30');
  });
});

describe('token handling', () => {
  it('does not put a failed token read into the log or the response', async () => {
    const lines: string[] = [];
    vi.spyOn(console, 'log').mockImplementation((line: unknown) => {
      lines.push(String(line));
    });
    const dependencies = fakeDependencies({
      loadToken: async () => {
        throw new Error(token);
      },
      log: (event) => {
        console.log(JSON.stringify(event));
      },
    });

    const outcome = await handleRequest(get('/users'), dependencies);
    expect(outcome.status).toBe(502);
    expect(JSON.stringify(outcome.response)).not.toContain(token);
    expect(lines.join('')).not.toContain(token);
    expect(vi.mocked(dependencies.fetch)).not.toHaveBeenCalled();
  });

  it('reads SSM once for two requests inside five minutes', async () => {
    const send = vi.fn(async (command: GetParameterCommand) => {
      expect(command.input.WithDecryption).toBe(true);
      return { $metadata: {}, Parameter: { Value: token } };
    });
    vi.spyOn(globalThis, 'fetch').mockImplementation(async () =>
      githubResponse(200, []),
    );
    const dependencies = buildDependencies(
      { send },
      { GITHUB_TOKEN_PARAMETER_NAME: '/github-client/github-token' },
    );

    expect((await handleRequest(get('/users'), dependencies)).status).toBe(200);
    expect((await handleRequest(get('/users'), dependencies)).status).toBe(200);
    expect(send).toHaveBeenCalledTimes(1);
  });

  it('fails closed when the parameter name is missing', async () => {
    const send = vi.fn();
    const dependencies = buildDependencies({ send }, {});
    const outcome = await handleRequest(get('/users'), dependencies);
    expect(outcome.status).toBe(502);
    expect(send).not.toHaveBeenCalled();
  });

  it('logs internal_error and never the thrown text', async () => {
    const logs: string[] = [];
    const outcome = await handleRequest(get('/users'), {
      ...fakeDependencies(),
      etagCache: {
        get() {
          throw new Error(token);
        },
        set() {
          return undefined;
        },
      } as unknown as EtagCache,
      log: (event) => logs.push(JSON.stringify(event)),
    });

    expect(outcome.status).toBe(502);
    expect(logs.join('')).toContain('"route":"unknown"');
    expect(logs.join('')).toContain('"reason":"internal_error"');
    expect(logs.join('')).not.toContain(token);
  });
});

describe('token rotation', () => {
  const rotated = 'ghp_rotated_token_value';

  function acceptsOnly(accepted: string) {
    return vi.fn<typeof fetch>(async (input, init) => {
      if (new Headers(init?.headers).get('authorization') !== `Bearer ${accepted}`) {
        return githubResponse(401, { message: 'Bad credentials' });
      }
      const isProfile = String(input).endsWith('/users/octocat');
      return githubResponse(200, isProfile ? { login: 'octocat' } : []);
    });
  }

  it('retries users once with the token read again from SSM', async () => {
    const fetchMock = acceptsOnly(rotated);
    const dependencies = fakeDependencies({
      fetch: fetchMock,
      refreshToken: vi.fn(async () => rotated),
    });

    const outcome = await handleRequest(get('/users'), dependencies);

    expect(outcome.status).toBe(200);
    expect(fetchMock).toHaveBeenCalledTimes(2);
    expect(vi.mocked(dependencies.refreshToken)).toHaveBeenCalledTimes(1);
  });

  it('retries both profile calls once when GitHub rejects the token', async () => {
    const fetchMock = acceptsOnly(rotated);
    const dependencies = fakeDependencies({
      fetch: fetchMock,
      refreshToken: vi.fn(async () => rotated),
    });

    const outcome = await handleRequest(get('/users/octocat/profile'), dependencies);

    expect(outcome.status).toBe(200);
    expect(fetchMock).toHaveBeenCalledTimes(4);
    expect(vi.mocked(dependencies.refreshToken)).toHaveBeenCalledTimes(1);
  });

  it('does not call GitHub again when SSM returns the rejected token', async () => {
    const fetchMock = acceptsOnly(rotated);
    const logs: string[] = [];
    const outcome = await handleRequest(
      get('/users'),
      fakeDependencies({
        fetch: fetchMock,
        log: (event) => logs.push(JSON.stringify(event)),
      }),
    );

    expect(outcome.status).toBe(502);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(logs.join('')).toContain('"reason":"github_unauthorized"');
  });

  it('keeps github_unauthorized when SSM cannot be read again', async () => {
    const fetchMock = acceptsOnly(rotated);
    const logs: string[] = [];
    const outcome = await handleRequest(
      get('/users'),
      fakeDependencies({
        fetch: fetchMock,
        refreshToken: vi.fn(async () => {
          throw new Error(token);
        }),
        log: (event) => logs.push(JSON.stringify(event)),
      }),
    );

    expect(outcome.status).toBe(502);
    expect(fetchMock).toHaveBeenCalledTimes(1);
    expect(logs.join('')).toContain('"reason":"github_unauthorized"');
    expect(logs.join('')).not.toContain(token);
  });

  it('does not retry when the second token is also rejected', async () => {
    const fetchMock = acceptsOnly('ghp_nobody_has_this');
    const dependencies = fakeDependencies({
      fetch: fetchMock,
      refreshToken: vi.fn(async () => rotated),
    });

    const outcome = await handleRequest(get('/users'), dependencies);

    expect(outcome.status).toBe(502);
    expect(fetchMock).toHaveBeenCalledTimes(2);
  });

  it('picks up a rotated SSM value before the cache expires', async () => {
    const send = vi
      .fn()
      .mockResolvedValueOnce({ $metadata: {}, Parameter: { Value: token } })
      .mockResolvedValueOnce({ $metadata: {}, Parameter: { Value: rotated } });
    vi.spyOn(globalThis, 'fetch').mockImplementation(acceptsOnly(rotated));
    const dependencies = buildDependencies(
      { send },
      { GITHUB_TOKEN_PARAMETER_NAME: '/github-client/github-token' },
    );

    expect((await handleRequest(get('/users'), dependencies)).status).toBe(200);
    expect((await handleRequest(get('/users'), dependencies)).status).toBe(200);
    expect(send).toHaveBeenCalledTimes(2);
  });
});

function get(
  path: string,
  query?: Record<string, string>,
): IncomingEvent {
  return {
    rawPath: path,
    requestContext: { http: { method: 'GET' } },
    queryStringParameters: query ?? null,
  };
}

function post(path: string): IncomingEvent {
  return {
    rawPath: path,
    requestContext: { http: { method: 'POST' } },
  };
}

function fakeDependencies(overrides: Partial<Dependencies> = {}): Dependencies {
  return {
    now: sequencedClock(1_000, 1_250),
    fetch: vi.fn<typeof fetch>(async () => githubResponse(200, [])),
    loadToken: vi.fn(async () => token),
    refreshToken: vi.fn(async () => token),
    etagCache: new EtagCache(),
    log: () => undefined,
    ...overrides,
  };
}

function sequencedClock(...times: number[]): () => number {
  let index = 0;
  return () => times[Math.min(index++, times.length - 1)] ?? 0;
}

function rejectAfter(ms: number): Promise<never> {
  return new Promise((_, reject) => {
    setTimeout(() => reject(new Error('not parallel')), ms);
  });
}
