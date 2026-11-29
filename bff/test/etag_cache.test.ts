import { describe, expect, it } from 'vitest';

import { EtagCache } from '../src/github/etag_cache';

describe('EtagCache', () => {
  it('drops the least recently used entry past the limit', () => {
    const cache = new EtagCache(2);
    cache.set('a', '1', { a: 1 });
    cache.set('b', '2', { b: 2 });
    expect(cache.get('a')?.etag).toBe('1');

    cache.set('c', '3', { c: 3 });

    expect(cache.get('b')).toBeUndefined();
    expect(cache.get('a')?.body).toEqual({ a: 1 });
    expect(cache.get('c')?.body).toEqual({ c: 3 });
  });

  it('stops once the map is empty', () => {
    const cache = new EtagCache(-1);
    cache.set('a', '1', { a: true });
    expect(cache.get('a')).toBeUndefined();
  });

  it('uses the default limit', () => {
    expect(new EtagCache().get('missing')).toBeUndefined();
  });
});
