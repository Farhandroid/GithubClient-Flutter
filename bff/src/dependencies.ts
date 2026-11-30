import type { EtagCache } from './github/etag_cache';
import type { LogEvent } from './log';

export type FetchLike = typeof fetch;

export type Dependencies = {
  now: () => number;
  fetch: FetchLike;
  loadToken: () => Promise<string>;
  refreshToken: () => Promise<string>;
  etagCache: EtagCache;
  log: (event: LogEvent) => void;
};

export type IncomingEvent = {
  rawPath?: string;
  requestContext?: { http?: { method?: string } };
  queryStringParameters?: Record<string, string | undefined> | null;
};
