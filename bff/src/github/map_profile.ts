import {
  booleanOrNull,
  integerOrNull,
  isRecord,
  stringOrNull,
} from './json_value';

export type ProfileJson = {
  login: string | null;
  name: string | null;
  avatar_url: string | null;
  bio: string | null;
  followers: number | null;
  following: number | null;
  public_repos: number | null;
};

export type RepositoryJson = {
  id: number | null;
  name: string | null;
  description: string | null;
  language: string | null;
  stargazers_count: number | null;
  updated_at: string | null;
  fork: boolean | null;
  html_url: string | null;
};

export function trimProfile(body: unknown): ProfileJson | null {
  if (!isRecord(body)) {
    return null;
  }
  return {
    login: stringOrNull(body.login),
    name: stringOrNull(body.name),
    avatar_url: stringOrNull(body.avatar_url),
    bio: stringOrNull(body.bio),
    followers: integerOrNull(body.followers),
    following: integerOrNull(body.following),
    public_repos: integerOrNull(body.public_repos),
  };
}

export function trimRepositories(body: unknown): RepositoryJson[] | null {
  if (!Array.isArray(body)) {
    return null;
  }

  const repositories: RepositoryJson[] = [];
  for (const item of body) {
    const repository = trimRepository(item);
    if (repository !== null) {
      repositories.push(repository);
    }
  }
  return repositories;
}

function trimRepository(value: unknown): RepositoryJson | null {
  if (!isRecord(value)) {
    return null;
  }
  return {
    id: integerOrNull(value.id),
    name: stringOrNull(value.name),
    description: stringOrNull(value.description),
    language: stringOrNull(value.language),
    stargazers_count: integerOrNull(value.stargazers_count),
    updated_at: stringOrNull(value.updated_at),
    fork: booleanOrNull(value.fork),
    html_url: stringOrNull(value.html_url),
  };
}
