import type { Dependencies } from '../dependencies';

export type TokenAttempt<T> =
  | { kind: 'done'; result: T }
  | { kind: 'token_unavailable' };

/**
 * Runs [request] with the cached token. When GitHub rejects it, reads the
 * token from SSM again and runs [request] once more with the new value, so a
 * rotated token is used at once instead of after the cache expires.
 *
 * When SSM still returns the rejected token, or cannot be read, the first
 * result is returned and GitHub is not called again.
 */
export async function withGithubToken<T>(
  dependencies: Pick<Dependencies, 'loadToken' | 'refreshToken'>,
  request: (token: string) => Promise<T>,
  isUnauthorized: (result: T) => boolean,
): Promise<TokenAttempt<T>> {
  let token: string;
  try {
    token = await dependencies.loadToken();
  } catch {
    return { kind: 'token_unavailable' };
  }

  const first = await request(token);
  if (!isUnauthorized(first)) {
    return { kind: 'done', result: first };
  }

  let refreshed: string;
  try {
    refreshed = await dependencies.refreshToken();
  } catch {
    return { kind: 'done', result: first };
  }
  if (refreshed === token) {
    return { kind: 'done', result: first };
  }
  return { kind: 'done', result: await request(refreshed) };
}
