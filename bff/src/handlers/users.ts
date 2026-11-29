import { githubApiBaseUrl } from '../config/constants';
import type { Dependencies } from '../dependencies';
import { getCached } from '../github/client';
import { trimUsers } from '../github/map_users';
import {
  githubFailureOutcome,
  invalidRequest,
  jsonResponse,
  upstreamFailure,
  type RouteOutcome,
} from '../http';
import { parseSince } from '../validation';

export async function users(
  sinceRaw: string | undefined,
  dependencies: Dependencies,
): Promise<RouteOutcome> {
  const parsed = parseSince(sinceRaw);
  if (!parsed.ok) {
    return invalidRequest('users');
  }

  const token = await readToken(dependencies);
  if (token === undefined) {
    return upstreamFailure('users', undefined, 'token_unavailable');
  }

  const url = new URL('/users', githubApiBaseUrl);
  if (parsed.since !== null) {
    url.searchParams.set('since', String(parsed.since));
  }

  const result = await getCached({
    url: url.toString(),
    token,
    fetch: dependencies.fetch,
    cache: dependencies.etagCache,
    parse: trimUsers,
  });

  if (result.kind === 'ok') {
    return {
      route: 'users',
      status: 200,
      response: jsonResponse(200, result.body),
    };
  }
  return githubFailureOutcome('users', result);
}

async function readToken(
  dependencies: Dependencies,
): Promise<string | undefined> {
  try {
    return await dependencies.loadToken();
  } catch {
    return undefined;
  }
}
