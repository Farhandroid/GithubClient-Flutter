import { afterEach, describe, expect, it, vi } from 'vitest';

import { logEvent } from '../src/log';

afterEach(() => {
  vi.restoreAllMocks();
});

describe('logEvent', () => {
  it('writes route, status and duration, and the login only when set', () => {
    const lines: string[] = [];
    vi.spyOn(console, 'log').mockImplementation((line: unknown) => {
      lines.push(String(line));
    });

    logEvent({ route: 'users', status: 200, durationMs: 12 });
    logEvent({
      route: 'profile',
      status: 200,
      durationMs: 20,
      login: 'octocat',
    });
    logEvent({
      route: 'users',
      status: 502,
      durationMs: 1,
      reason: 'github_network',
      githubStatus: 0,
    });

    expect(JSON.parse(lines[0] ?? '{}')).toEqual({
      route: 'users',
      status: 200,
      durationMs: 12,
    });
    expect(JSON.parse(lines[1] ?? '{}')).toEqual({
      route: 'profile',
      status: 200,
      durationMs: 20,
      login: 'octocat',
    });
    expect(JSON.parse(lines[2] ?? '{}')).toEqual({
      route: 'users',
      status: 502,
      durationMs: 1,
      reason: 'github_network',
    });
  });
});
