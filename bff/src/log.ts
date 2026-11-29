export const failureReasons = [
  'invalid_request',
  'not_found',
  'rate_limited',
  'token_unavailable',
  'internal_error',
  'github_unauthorized',
  'github_timeout',
  'github_network',
  'github_redirect',
  'github_status',
  'github_bad_body',
] as const;

export type FailureReason = (typeof failureReasons)[number];

export type LogEvent = {
  route: string;
  status: number;
  durationMs: number;
  login?: string;
  reason?: FailureReason;
  githubStatus?: number;
};

export function logEvent(event: LogEvent): void {
  const payload: Record<string, string | number> = {
    route: event.route,
    status: event.status,
    durationMs: event.durationMs,
  };
  if (event.login !== undefined) {
    payload.login = event.login;
  }
  if (event.reason !== undefined) {
    payload.reason = event.reason;
  }
  if (event.githubStatus !== undefined && event.githubStatus > 0) {
    payload.githubStatus = event.githubStatus;
  }
  console.log(JSON.stringify(payload));
}
