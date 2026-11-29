import { describe, expect, it } from 'vitest';

import { isValidLogin, parseSince } from '../src/validation';

describe('login', () => {
  it('accepts a github-shaped login of at most 39 characters', () => {
    expect(isValidLogin('a')).toBe(true);
    expect(isValidLogin('Octocat')).toBe(true);
    expect(isValidLogin('a-b')).toBe(true);
    expect(isValidLogin('a'.repeat(39))).toBe(true);
  });

  it('rejects an empty, hyphen-leading, or too-long login', () => {
    expect(isValidLogin('')).toBe(false);
    expect(isValidLogin('-a')).toBe(false);
    expect(isValidLogin('a_b')).toBe(false);
    expect(isValidLogin('a.b')).toBe(false);
    expect(isValidLogin('a'.repeat(40))).toBe(false);
  });
});

describe('since', () => {
  it('treats a missing value as the first page', () => {
    expect(parseSince(undefined)).toEqual({ ok: true, since: null });
  });

  it('accepts zero and a positive integer', () => {
    expect(parseSince('0')).toEqual({ ok: true, since: 0 });
    expect(parseSince('15')).toEqual({ ok: true, since: 15 });
  });

  it('rejects anything that is not a canonical non-negative integer', () => {
    for (const raw of ['', '-1', '1.5', '01', '1e2', ' 1', '1,2', '9007199254740992']) {
      expect(parseSince(raw)).toEqual({ ok: false });
    }
  });
});
