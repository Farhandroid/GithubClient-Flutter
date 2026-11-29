import type { APIGatewayProxyStructuredResultV2 } from 'aws-lambda';

import {
  rateLimitResponseHeaders,
  type GithubFailure,
} from './github/client';
import type { FailureReason } from './log';

export type RouteOutcome = {
  route: string;
  status: number;
  login?: string;
  reason?: FailureReason;
  githubStatus?: number;
  response: APIGatewayProxyStructuredResultV2;
};

export function jsonResponse(
  status: number,
  body: unknown,
  extraHeaders: Record<string, string> = {},
): APIGatewayProxyStructuredResultV2 {
  return {
    statusCode: status,
    headers: {
      'content-type': 'application/json',
      'cache-control': 'no-store',
      ...extraHeaders,
    },
    body: JSON.stringify(body),
  };
}

export function invalidRequest(route: string): RouteOutcome {
  return {
    route,
    status: 400,
    reason: 'invalid_request',
    response: jsonResponse(400, { error: 'invalid_request' }),
  };
}

export function upstreamFailure(
  route: string,
  login: string | undefined,
  reason: FailureReason,
  githubStatus?: number,
): RouteOutcome {
  return {
    route,
    status: 502,
    login,
    reason,
    githubStatus,
    response: jsonResponse(502, { error: 'upstream_failure' }),
  };
}

export function githubFailureOutcome(
  route: string,
  failure: GithubFailure,
  login?: string,
): RouteOutcome {
  switch (failure.kind) {
    case 'not_found':
      return {
        route,
        status: 404,
        login,
        reason: 'not_found',
        response: jsonResponse(404, { error: 'not_found' }),
      };
    case 'rate_limited':
      return {
        route,
        status: 429,
        login,
        reason: 'rate_limited',
        response: jsonResponse(
          429,
          { error: 'rate_limited' },
          rateLimitResponseHeaders(failure.headers),
        ),
      };
    case 'unauthorized':
      return upstreamFailure(route, login, 'github_unauthorized');
    case 'timeout':
      return upstreamFailure(route, login, 'github_timeout');
    case 'network':
      return upstreamFailure(route, login, 'github_network');
    case 'redirect':
      return upstreamFailure(route, login, 'github_redirect');
    case 'bad_body':
      return upstreamFailure(route, login, 'github_bad_body');
    case 'status':
      return upstreamFailure(route, login, 'github_status', failure.status);
  }
}
