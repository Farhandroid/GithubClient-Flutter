import {
  githubApiVersion,
  githubTimeoutMs,
  githubUserAgent,
} from '../config/constants';
import type { EtagCache } from './etag_cache';

export type RateLimitHeaders = {
  remaining?: string;
  reset?: string;
  retryAfter?: string;
};

export type GithubFailure =
  | { kind: 'not_found' }
  | { kind: 'rate_limited'; headers: RateLimitHeaders }
  | { kind: 'unauthorized' }
  | { kind: 'timeout' }
  | { kind: 'network' }
  | { kind: 'redirect' }
  | { kind: 'bad_body' }
  | { kind: 'status'; status: number };

export type GithubResult<T> = { kind: 'ok'; body: T } | GithubFailure;

type FetchLike = typeof fetch;

export async function getCached<T>(options: {
  url: string;
  token: string;
  fetch: FetchLike;
  cache: EtagCache;
  parse: (body: unknown, link: string | null) => T | null;
  timeoutMs?: number;
}): Promise<GithubResult<T>> {
  const cached = options.cache.get(options.url);
  const headers = new Headers({
    Accept: 'application/vnd.github+json',
    'X-GitHub-Api-Version': githubApiVersion,
    'User-Agent': githubUserAgent,
    Authorization: `Bearer ${options.token}`,
  });
  if (cached !== undefined) {
    headers.set('If-None-Match', cached.etag);
  }

  let response: Response;
  try {
    response = await options.fetch(options.url, {
      headers,
      redirect: 'manual',
      signal: AbortSignal.timeout(options.timeoutMs ?? githubTimeoutMs),
    });
  } catch (error) {
    if (isTimeout(error)) {
      return { kind: 'timeout' };
    }
    return { kind: 'network' };
  }

  if (response.status === 304) {
    await discardBody(response);
    if (cached === undefined) {
      return { kind: 'status', status: response.status };
    }
    // The cache stores only values this parser already accepted.
    return { kind: 'ok', body: cached.body as T };
  }

  if (isRedirect(response.status)) {
    await discardBody(response);
    return { kind: 'redirect' };
  }

  if (response.status === 404) {
    await discardBody(response);
    return { kind: 'not_found' };
  }

  if (response.status === 401) {
    await discardBody(response);
    return { kind: 'unauthorized' };
  }

  if (isRateLimited(response.status, response.headers)) {
    const rateLimitHeaders = readRateLimitHeaders(response.headers);
    await discardBody(response);
    return { kind: 'rate_limited', headers: rateLimitHeaders };
  }

  if (response.status !== 200) {
    await discardBody(response);
    return { kind: 'status', status: response.status };
  }

  let parsed: unknown;
  try {
    parsed = JSON.parse(await response.text()) as unknown;
  } catch {
    return { kind: 'bad_body' };
  }

  const body = options.parse(parsed, response.headers.get('link'));
  if (body === null) {
    return { kind: 'bad_body' };
  }

  const etag = response.headers.get('etag');
  if (etag !== null && etag.length > 0) {
    options.cache.set(options.url, etag, body);
  }
  return { kind: 'ok', body };
}

export function rateLimitResponseHeaders(
  headers: RateLimitHeaders,
): Record<string, string> {
  const response: Record<string, string> = {};
  if (headers.remaining !== undefined) {
    response['x-ratelimit-remaining'] = headers.remaining;
  }
  if (headers.reset !== undefined) {
    response['x-ratelimit-reset'] = headers.reset;
  }
  if (headers.retryAfter !== undefined) {
    response['retry-after'] = headers.retryAfter;
  }
  return response;
}

function isRateLimited(status: number, headers: Headers): boolean {
  if (status === 429) {
    return true;
  }
  if (status !== 403) {
    return false;
  }
  return (
    headers.get('x-ratelimit-remaining') === '0' ||
    (headers.get('retry-after') ?? '').length > 0
  );
}

function readRateLimitHeaders(headers: Headers): RateLimitHeaders {
  return {
    remaining: headerOrUndefined(headers, 'x-ratelimit-remaining'),
    reset: headerOrUndefined(headers, 'x-ratelimit-reset'),
    retryAfter: headerOrUndefined(headers, 'retry-after'),
  };
}

function headerOrUndefined(
  headers: Headers,
  name: string,
): string | undefined {
  return headers.get(name) ?? undefined;
}

function isTimeout(error: unknown): boolean {
  if (typeof error !== 'object' || error === null || !('name' in error)) {
    return false;
  }
  return error.name === 'TimeoutError' || error.name === 'AbortError';
}

function isRedirect(status: number): boolean {
  return (
    status === 301 ||
    status === 302 ||
    status === 303 ||
    status === 307 ||
    status === 308
  );
}

async function discardBody(response: Response): Promise<void> {
  try {
    await response.body?.cancel();
  } catch {
    // The GitHub error body is unused. A cancel failure stays inside the BFF.
  }
}
