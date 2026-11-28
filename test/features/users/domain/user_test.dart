import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';

void main() {
  const user = User(
    id: 1,
    login: 'mojombo',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
  );

  test('equal users have the same hash code', () {
    const same = User(
      id: 1,
      login: 'mojombo',
      avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
    );
    const other = User(
      id: 2,
      login: 'defunkt',
      avatarUrl: 'https://avatars.githubusercontent.com/u/2?v=4',
    );

    expect(user, same);
    expect(user.hashCode, same.hashCode);
    expect(user, isNot(other));
  });
}
