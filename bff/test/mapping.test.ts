import { describe, expect, it } from 'vitest';

import { trimProfile, trimRepositories } from '../src/github/map_profile';
import { trimUsers } from '../src/github/map_users';
import { nextSinceFromLink } from '../src/github/next_since';

const secret = 'ghp_super_secret_token_value';

describe('trimUsers', () => {
  it('keeps only id, login and avatar_url and reads next_since', () => {
    const payload = trimUsers(
      [
        {
          id: 1,
          login: 'octocat',
          avatar_url: 'https://example.com/a',
          site_admin: true,
          token: secret,
        },
        'skip-me',
        { id: 'bad', login: 'still-here', avatar_url: 4 },
      ],
      '<https://api.github.com/users?since=0>; rel="first", <https://api.github.com/users?since=46>; rel="next"',
    );

    expect(payload).toEqual({
      users: [
        { id: 1, login: 'octocat', avatar_url: 'https://example.com/a' },
        { id: null, login: 'still-here', avatar_url: null },
      ],
      next_since: 46,
    });
    expect(JSON.stringify(payload)).not.toContain(secret);
    expect(JSON.stringify(payload)).not.toContain('site_admin');
  });

  it('returns null when the body is not a list', () => {
    expect(trimUsers({ users: [] }, null)).toBeNull();
  });
});

describe('trimProfile', () => {
  it('keeps the profile and repository fields the app reads', () => {
    const profile = trimProfile({
      login: 'octocat',
      name: 'Octo',
      avatar_url: 'https://example.com/a',
      bio: null,
      followers: 2,
      following: 3,
      public_repos: 4,
      email: secret,
    });
    const repositories = trimRepositories([
      {
        id: 9,
        name: 'hello',
        description: null,
        language: 'Dart',
        stargazers_count: 1,
        updated_at: '2026-01-02T00:00:00Z',
        fork: 'yes',
        html_url: 'https://github.com/octocat/hello',
        owner: { login: 'octocat' },
        token: secret,
      },
      null,
    ]);

    expect(profile).toEqual({
      login: 'octocat',
      name: 'Octo',
      avatar_url: 'https://example.com/a',
      bio: null,
      followers: 2,
      following: 3,
      public_repos: 4,
    });
    expect(repositories).toEqual([
      {
        id: 9,
        name: 'hello',
        description: null,
        language: 'Dart',
        stargazers_count: 1,
        updated_at: '2026-01-02T00:00:00Z',
        fork: null,
        html_url: 'https://github.com/octocat/hello',
      },
    ]);
    expect(JSON.stringify({ profile, repositories })).not.toContain(secret);
    expect(JSON.stringify(repositories)).not.toContain('owner');
  });

  it('returns null for the wrong top-level shape', () => {
    expect(trimProfile([])).toBeNull();
    expect(trimRepositories({})).toBeNull();
  });
});

describe('nextSinceFromLink', () => {
  it('returns null when there is no usable next link', () => {
    expect(nextSinceFromLink(null)).toBeNull();
    expect(nextSinceFromLink('')).toBeNull();
    expect(nextSinceFromLink('no next link')).toBeNull();
    expect(nextSinceFromLink('<not a url>; rel="next"')).toBeNull();
    expect(nextSinceFromLink('<https://api.github.com/users>; rel="next"')).toBeNull();
    expect(
      nextSinceFromLink(
        '<https://api.github.com/users?since=9007199254740992>; rel="next"',
      ),
    ).toBeNull();
  });
});
