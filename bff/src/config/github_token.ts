export type TokenCache = {
  value: string | undefined;
  expiresAtMs: number;
};

export type TokenLoadOptions = {
  parameterName: string;
  now: () => number;
  ttlMs: number;
  cache: TokenCache;
  getParameter: (name: string) => Promise<string>;
};

export async function loadGithubToken(
  options: TokenLoadOptions,
): Promise<string> {
  const cached = options.cache.value;
  if (cached !== undefined && options.cache.expiresAtMs > options.now()) {
    return cached;
  }
  return refreshGithubToken(options);
}

/** Reads the token from SSM even when the cached value has not expired. */
export async function refreshGithubToken(
  options: TokenLoadOptions,
): Promise<string> {
  const now = options.now();
  const value = await options.getParameter(options.parameterName);
  options.cache.value = value;
  options.cache.expiresAtMs = now + options.ttlMs;
  return value;
}
