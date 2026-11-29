/** GitHub REST API version. Keep this equal to ApiConfig.apiVersion in the app. */
export const githubApiVersion = '2026-03-10';

export const githubApiBaseUrl = 'https://api.github.com';

export const githubTimeoutMs = 8_000;

export const tokenTtlMs = 5 * 60 * 1000;

export const etagCacheMaxEntries = 200;

export const githubUserAgent = 'github-client-bff';
