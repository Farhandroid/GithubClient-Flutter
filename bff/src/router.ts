import type { Dependencies, IncomingEvent } from './dependencies';
import { health } from './handlers/health';
import { profile } from './handlers/profile';
import { users } from './handlers/users';
import { jsonResponse, type RouteOutcome } from './http';

const profilePath = /^\/users\/([^/]+)\/profile$/;

export async function dispatch(
  event: IncomingEvent,
  dependencies: Dependencies,
): Promise<RouteOutcome> {
  const method = event.requestContext?.http?.method ?? '';
  const path = event.rawPath ?? '';
  if (method !== 'GET') {
    return notFound();
  }
  if (path === '/health') {
    return health();
  }
  if (path === '/users') {
    return users(event.queryStringParameters?.since, dependencies);
  }

  const login = profilePath.exec(path)?.[1];
  if (login !== undefined) {
    return profile(login, dependencies);
  }
  return notFound();
}

function notFound(): RouteOutcome {
  return {
    route: 'unknown',
    status: 404,
    reason: 'not_found',
    response: jsonResponse(404, { error: 'not_found' }),
  };
}
