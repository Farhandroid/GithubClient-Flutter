import { githubApiBaseUrl } from '../config/constants';
import type { Dependencies } from '../dependencies';
import { getCached } from '../github/client';
import { trimProfile, trimRepositories } from '../github/map_profile';
import { withGithubToken } from '../github/with_github_token';
import {
  githubFailureOutcome,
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

  const attempt = await withGithubToken(
    dependencies,
    (token) =>
      Promise.all([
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
      ]),
    (results) => results.some((result) => result.kind === 'unauthorized'),
  );
  if (attempt.kind === 'token_unavailable') {
    return upstreamFailure('profile', login, 'token_unavailable');
  }

  const [profileResult, repositoryResult] = attempt.result;
  const rateLimited = [profileResult, repositoryResult].find(
    (result) => result.kind === 'rate_limited',
  );
  if (rateLimited?.kind === 'rate_limited') {
    return githubFailureOutcome('profile', rateLimited, login);
  }
  const notFound = [profileResult, repositoryResult].find(
    (result) => result.kind === 'not_found',
  );
  if (notFound?.kind === 'not_found') {
    return githubFailureOutcome('profile', notFound, login);
  }
  if (profileResult.kind !== 'ok') {
    return githubFailureOutcome('profile', profileResult, login);
  }
  if (repositoryResult.kind !== 'ok') {
    return githubFailureOutcome('profile', repositoryResult, login);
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
