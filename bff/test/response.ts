import type { APIGatewayProxyStructuredResultV2 } from 'aws-lambda';

export function githubResponse(
  status: number,
  body: unknown,
  headers: Record<string, string> = {},
): Response {
  return new Response(status === 304 || status === 302 ? null : JSON.stringify(body), {
    status,
    headers,
  });
}

export function readJson(result: APIGatewayProxyStructuredResultV2): unknown {
  if (result.body === undefined) {
    throw new Error('missing body');
  }
  return JSON.parse(result.body) as unknown;
}

export function header(
  result: APIGatewayProxyStructuredResultV2,
  name: string,
): string | undefined {
  const value = result.headers?.[name];
  return typeof value === 'string' ? value : undefined;
}
