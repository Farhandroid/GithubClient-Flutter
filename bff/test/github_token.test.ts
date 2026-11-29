import { describe, expect, it, vi } from 'vitest';

import { tokenTtlMs } from '../src/config/constants';
import { loadGithubToken, type TokenCache } from '../src/config/github_token';

const token = 'ghp_super_secret_token_value';

describe('loadGithubToken', () => {
  it('calls SSM once until the cache expires', async () => {
    let now = 1_000;
    const getParameter = vi.fn(async () => token);
    const cache: TokenCache = { value: undefined, expiresAtMs: 0 };
    const options = {
      parameterName: '/github-client/github-token',
      now: () => now,
      ttlMs: tokenTtlMs,
      cache,
      getParameter,
    };

    await expect(loadGithubToken(options)).resolves.toBe(token);
    await expect(loadGithubToken(options)).resolves.toBe(token);
    expect(getParameter).toHaveBeenCalledTimes(1);

    now += tokenTtlMs;
    await expect(loadGithubToken(options)).resolves.toBe(token);
    expect(getParameter).toHaveBeenCalledTimes(2);
  });

  it('does not cache a failed read', async () => {
    const cache: TokenCache = { value: undefined, expiresAtMs: 0 };
    const getParameter = vi.fn(async () => {
      throw new Error(token);
    });

    await expect(
      loadGithubToken({
        parameterName: '/github-client/github-token',
        now: () => 0,
        ttlMs: tokenTtlMs,
        cache,
        getParameter,
      }),
    ).rejects.toThrow(token);
    expect(cache.value).toBeUndefined();
  });
});
