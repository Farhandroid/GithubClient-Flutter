import type { APIGatewayProxyStructuredResultV2 } from 'aws-lambda';

import { tokenTtlMs } from './config/constants';
import { loadGithubToken, type TokenCache } from './config/github_token';
import { readTokenFromSsm, type ParameterReader } from './config/ssm';
import type { Dependencies, IncomingEvent } from './dependencies';
import { EtagCache } from './github/etag_cache';
import { jsonResponse, type RouteOutcome } from './http';
import { logEvent } from './log';
import { dispatch } from './router';

export function buildDependencies(
  client: ParameterReader,
  env: NodeJS.ProcessEnv = process.env,
): Dependencies {
  const cache: TokenCache = { value: undefined, expiresAtMs: 0 };
  const parameterName = env.GITHUB_TOKEN_PARAMETER_NAME ?? '';
  return {
    now: () => Date.now(),
    fetch: (input, init) => fetch(input, init),
    etagCache: new EtagCache(),
    log: logEvent,
    loadToken: () =>
      loadGithubToken({
        parameterName,
        cache,
        now: () => Date.now(),
        ttlMs: tokenTtlMs,
        getParameter: (name) => readTokenFromSsm(client, name),
      }),
  };
}

export function createHandler(dependencies: Dependencies) {
  return function handle(
    event: IncomingEvent,
  ): Promise<APIGatewayProxyStructuredResultV2> {
    return handleRequest(event, dependencies).then((outcome) => outcome.response);
  };
}

export async function handleRequest(
  event: IncomingEvent,
  dependencies: Dependencies,
): Promise<RouteOutcome> {
  const started = dependencies.now();
  let outcome: RouteOutcome;
  try {
    outcome = await dispatch(event, dependencies);
  } catch {
    outcome = {
      route: 'unknown',
      status: 502,
      reason: 'github_bad_body',
      response: jsonResponse(502, { error: 'upstream_failure' }),
    };
  }

  dependencies.log({
    route: outcome.route,
    status: outcome.status,
    durationMs: dependencies.now() - started,
    ...(outcome.login === undefined ? {} : { login: outcome.login }),
    ...(outcome.reason === undefined ? {} : { reason: outcome.reason }),
    ...(outcome.githubStatus === undefined
      ? {}
      : { githubStatus: outcome.githubStatus }),
  });
  return outcome;
}
