import { describe, expect, it, vi } from 'vitest';

import { tokenTtlMs } from '../src/config/constants';
import {
  loadGithubToken,
  refreshGithubToken,
  type TokenCache,
} from '../src/config/github_token';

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

  it('refresh reads SSM before the cache expires and caches the new value', async () => {
    const rotated = 'ghp_rotated_token_value';
    const getParameter = vi
      .fn<(name: string) => Promise<string>>()
      .mockResolvedValueOnce(token)
      .mockResolvedValueOnce(rotated);
    const cache: TokenCache = { value: undefined, expiresAtMs: 0 };
    const options = {
      parameterName: '/github-client/github-token',
      now: () => 1_000,
      ttlMs: tokenTtlMs,
      cache,
      getParameter,
    };

    await expect(loadGithubToken(options)).resolves.toBe(token);
    await expect(refreshGithubToken(options)).resolves.toBe(rotated);
    await expect(loadGithubToken(options)).resolves.toBe(rotated);
    expect(getParameter).toHaveBeenCalledTimes(2);
    expect(cache.expiresAtMs).toBe(1_000 + tokenTtlMs);
  });
});
