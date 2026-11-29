const loginPattern = /^[A-Za-z0-9](?:[A-Za-z0-9-]{0,38})$/;
const sincePattern = /^(0|[1-9][0-9]*)$/;

export function isValidLogin(login: string): boolean {
  return loginPattern.test(login);
}

export type ParsedSince =
  | { ok: true; since: number | null }
  | { ok: false };

export function parseSince(raw: string | undefined): ParsedSince {
  if (raw === undefined) {
    return { ok: true, since: null };
  }
  if (!sincePattern.test(raw)) {
    return { ok: false };
  }

  const since = Number(raw);
  if (!Number.isSafeInteger(since)) {
    return { ok: false };
  }
  return { ok: true, since };
}
