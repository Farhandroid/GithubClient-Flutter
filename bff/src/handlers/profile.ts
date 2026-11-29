import { githubApiBaseUrl } from '../config/constants';
import type { Dependencies } from '../dependencies';
import { getCached, rateLimitResponseHeaders } from '../github/client';
import { trimProfile, trimRepositories } from '../github/map_profile';
import {
  invalidRequest,
  jsonResponse,
  upstreamFailure,
  type RouteOutcome,
} from '../http';
import { isValidLogin } from '../validation';

export async function profile(
  login: string,
  dependencies: Dependencies,
): Promise<RouteOutcome> {
  if (!isValidLogin(login)) {
    return invalidRequest('profile');
  }

  let token: string;
  try {
    token = await dependencies.loadToken();
  } catch {
    return upstreamFailure('profile', login);
  }

  const profileUrl = new URL(
    `/users/${encodeURIComponent(login)}`,
    githubApiBaseUrl,
  ).toString();
  const repositoryUrl = new URL(
    `/users/${encodeURIComponent(login)}/repos`,
    githubApiBaseUrl,
  );
  repositoryUrl.searchParams.set('per_page', '100');
  repositoryUrl.searchParams.set('sort', 'updated');

  const [profileResult, repositoryResult] = await Promise.all([
    getCached({
      url: profileUrl,
      token,
      fetch: dependencies.fetch,
      cache: dependencies.etagCache,
      parse: (body) => trimProfile(body),
    }),
    getCached({
      url: repositoryUrl.toString(),
      token,
      fetch: dependencies.fetch,
      cache: dependencies.etagCache,
      parse: (body) => trimRepositories(body),
    }),
  ]);

  const rateLimited = [profileResult, repositoryResult].find(
    (result) => result.kind === 'rate_limited',
  );
  if (rateLimited?.kind === 'rate_limited') {
    return {
      route: 'profile',
      status: 429,
      login,
      response: jsonResponse(
        429,
        { error: 'rate_limited' },
        rateLimitResponseHeaders(rateLimited.headers),
      ),
    };
  }
  if (
    profileResult.kind === 'not_found' ||
    repositoryResult.kind === 'not_found'
  ) {
    return {
      route: 'profile',
      status: 404,
      login,
      response: jsonResponse(404, { error: 'not_found' }),
    };
  }
  if (profileResult.kind !== 'ok' || repositoryResult.kind !== 'ok') {
    return upstreamFailure('profile', login);
  }

  return {
    route: 'profile',
    status: 200,
    login,
    response: jsonResponse(200, {
      profile: profileResult.body,
      repositories: repositoryResult.body,
    }),
  };
}
