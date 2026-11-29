import { isRecord, integerOrNull, stringOrNull } from './json_value';
import { nextSinceFromLink } from './next_since';

export type UserJson = {
  id: number | null;
  login: string | null;
  avatar_url: string | null;
};

export type UsersPayload = {
  users: UserJson[];
  next_since: number | null;
};

export function trimUsers(
  body: unknown,
  link: string | null,
): UsersPayload | null {
  if (!Array.isArray(body)) {
    return null;
  }

  const users: UserJson[] = [];
  for (const item of body) {
    const user = trimUser(item);
    if (user !== null) {
      users.push(user);
    }
  }
  return { users, next_since: nextSinceFromLink(link) };
}

function trimUser(value: unknown): UserJson | null {
  if (!isRecord(value)) {
    return null;
  }
  return {
    id: integerOrNull(value.id),
    login: stringOrNull(value.login),
    avatar_url: stringOrNull(value.avatar_url),
  };
}
