export type TokenCache = {
  value: string | undefined;
  expiresAtMs: number;
};

export async function loadGithubToken(options: {
  parameterName: string;
  now: () => number;
  ttlMs: number;
  cache: TokenCache;
  getParameter: (name: string) => Promise<string>;
}): Promise<string> {
  const now = options.now();
  const cached = options.cache.value;
  if (cached !== undefined && options.cache.expiresAtMs > now) {
    return cached;
  }

  const value = await options.getParameter(options.parameterName);
  options.cache.value = value;
  options.cache.expiresAtMs = now + options.ttlMs;
  return value;
}
