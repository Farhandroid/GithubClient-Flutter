import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/domain/get_users.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:mocktail/mocktail.dart';

class _MockUserRepository extends Mock implements UserRepository;

void main() {
  test('delegates to the repository', () async {
    final repository = _MockUserRepository();
    const users = [
      User(id: 1, login: 'mojombo', avatarUrl: 'https://example.com/1'),
    ];
    when(repository.getUsers).thenAnswer((_) async => users);

    final result = await GetUsers(repository)();

    expect(result, users);
    verify(repository.getUsers).called(1);
  });
}
