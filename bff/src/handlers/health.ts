import { jsonResponse, type RouteOutcome } from '../http';

export function health(): RouteOutcome {
  return {
    route: 'health',
    status: 200,
    response: jsonResponse(200, { status: 'ok' }),
  };
}
