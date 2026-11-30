import { afterEach, describe, expect, it, vi } from 'vitest';

import { handleRequest } from '../src/app';
import type { Dependencies, IncomingEvent } from '../src/dependencies';
import { EtagCache } from '../src/github/etag_cache';
import { logEvent } from '../src/log';
import { githubResponse } from './response';

const token = 'ghp_super_secret_token_value';
const secretBody = 'github-error-body-should-not-be-logged';
const secretHeader = 'x-github-secret-header-value';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('failure reasons', () => {
  it('logs one fixed reason for each failure and never logs secrets', async () => {
    const lines: string[] = [];
    vi.spyOn(console, 'log').mockImplementation((line: unknown) => {
      lines.push(String(line));
    });

    const cases: Array<{
      name: string;
      event: IncomingEvent;
      fetch?: Dependencies['fetch'];
      loadToken?: Dependencies['loadToken'];
      reason: string;
      githubStatus?: number;
    }> = [
      {
        name: 'invalid since',
        event: get('/users', { since: '01' }),
        reason: 'invalid_request',
      },
      {
        name: 'unknown path',
        event: get('/nope'),
        reason: 'not_found',
      },
      {
        name: 'rate limit',
        event: get('/users'),
        fetch: async () =>
          githubResponse(429, { message: secretBody }, {
            'retry-after': '8',
            'x-ratelimit-remaining': '0',
            'x-secret': secretHeader,
          }),
        reason: 'rate_limited',
      },
      {
        name: 'missing token',
        event: get('/users'),
        loadToken: async () => {
          throw new Error(token);
        },
        reason: 'token_unavailable',
      },
      {
        name: 'github 401',
        event: get('/users'),
        fetch: async () =>
          githubResponse(
            401,
            { message: secretBody, token },
            { authorization: `Bearer ${token}` },
          ),
        reason: 'github_unauthorized',
      },
      {
        name: 'timeout',
        event: get('/users'),
        fetch: async () => {
          throw new DOMException('The operation was aborted', 'TimeoutError');
        },
        reason: 'github_timeout',
      },
      {
        name: 'redirect',
        event: get('/users'),
        fetch: async () =>
          githubResponse(302, { message: secretBody }, {
            location: 'https://evil.example/steal',
          }),
        reason: 'github_redirect',
      },
      {
        name: 'other status',
        event: get('/users'),
        fetch: async () =>
          githubResponse(500, { message: secretBody, token }, {
            'x-secret': secretHeader,
          }),
        reason: 'github_status',
        githubStatus: 500,
      },
      {
        name: 'bad body',
        event: get('/users'),
        fetch: async () => githubResponse(200, { message: secretBody, token }),
        reason: 'github_bad_body',
      },
      {
        name: 'connection error',
        event: get('/users'),
        fetch: async () => {
          throw { code: token };
        },
        reason: 'github_network',
      },
      {
        name: 'abort',
        event: get('/users'),
        fetch: async () => {
          throw new DOMException('aborted', 'AbortError');
        },
        reason: 'github_timeout',
      },
      {
        name: 'profile status',
        event: get('/users/octocat/profile'),
        fetch: async (input) => {
          if (String(input).includes('/repos?')) {
            return githubResponse(200, []);
          }
          return githubResponse(500, { message: secretBody, token });
        },
        reason: 'github_status',
        githubStatus: 500,
      },
    ];

    for (const example of cases) {
      lines.length = 0;
      await handleRequest(example.event, dependencies(example));
      const line = lines.join('\n');
      const logged = JSON.parse(lines[0] ?? '{}') as {
        reason?: string;
        githubStatus?: number;
      };
      expect(logged.reason, example.name).toBe(example.reason);
      expect(logged.githubStatus, example.name).toBe(example.githubStatus);
      expect(line, example.name).not.toContain(token);
      expect(line, example.name).not.toContain(secretBody);
      expect(line, example.name).not.toContain(secretHeader);
      expect(line, example.name).not.toContain('authorization');
      expect(line, example.name).not.toContain('Bearer');
      expect(line, example.name).not.toContain('evil.example');
    }
  });

  it('logs internal_error and never the thrown message', async () => {
    const lines: string[] = [];
    vi.spyOn(console, 'log').mockImplementation((line: unknown) => {
      lines.push(String(line));
    });
    const thrown = `cache exploded ${token}`;

    const outcome = await handleRequest(get('/users'), {
      ...dependencies({}),
      etagCache: {
        get() {
          throw new Error(thrown);
        },
        set() {
          return undefined;
        },
      } as unknown as EtagCache,
    });

    const line = lines.join('\n');
    const logged = JSON.parse(lines[0] ?? '{}') as { reason?: string };
    expect(outcome.status).toBe(502);
    expect(logged.reason).toBe('internal_error');
    expect(line).toContain('"route":"unknown"');
    expect(line).not.toContain(token);
    expect(line).not.toContain('cache exploded');
  });
});

function dependencies(example: {
  fetch?: Dependencies['fetch'];
  loadToken?: Dependencies['loadToken'];
}): Dependencies {
  return {
    now: () => 1_000,
    fetch: example.fetch ?? (async () => githubResponse(200, [])),
    loadToken: example.loadToken ?? (async () => token),
    refreshToken: async () => token,
    etagCache: new EtagCache(),
    log: logEvent,
  };
}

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
