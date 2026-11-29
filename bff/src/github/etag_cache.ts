import { etagCacheMaxEntries } from '../config/constants';

type CacheEntry = {
  etag: string;
  body: unknown;
};

/** Remembers a few GitHub responses so a 304 can be answered without a body. */
export class EtagCache {
  private readonly entries = new Map<string, CacheEntry>();

  constructor(private readonly maxEntries = etagCacheMaxEntries) {}

  get(url: string): CacheEntry | undefined {
    const entry = this.entries.get(url);
    if (entry === undefined) {
      return undefined;
    }
    this.entries.delete(url);
    this.entries.set(url, entry);
    return entry;
  }

  set(url: string, etag: string, body: unknown): void {
    this.entries.delete(url);
    this.entries.set(url, { etag, body });
    while (this.entries.size > this.maxEntries) {
      const oldest = this.entries.keys().next().value;
      if (oldest === undefined) {
        return;
      }
      this.entries.delete(oldest);
    }
  }
}
