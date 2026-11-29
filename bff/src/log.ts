export type LogEvent = {
  route: string;
  status: number;
  durationMs: number;
  login?: string;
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
  console.log(JSON.stringify(payload));
}
