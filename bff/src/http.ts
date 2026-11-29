import type { APIGatewayProxyStructuredResultV2 } from 'aws-lambda';

export type RouteOutcome = {
  route: string;
  status: number;
  login?: string;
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
    response: jsonResponse(400, { error: 'invalid_request' }),
  };
}

export function upstreamFailure(route: string, login?: string): RouteOutcome {
  return {
    route,
    status: 502,
    login,
    response: jsonResponse(502, { error: 'upstream_failure' }),
  };
}
