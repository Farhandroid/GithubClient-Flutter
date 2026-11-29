import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_notifier.dart';
import 'package:mocktail/mocktail.dart';

class _MockUserRepository extends Mock implements UserRepository;

void main() {
  const users = [
    User(id: 1, login: 'mojombo', avatarUrl: 'https://example.com/1'),
  ];

  test('loads users', () async {
    final repository = _MockUserRepository();
    when(repository.getUsers).thenAnswer((_) async => users);
    final container = ProviderContainer.test(
      overrides: [userRepositoryProvider.overrideWithValue(repository)],
    );

    expect(container.read(userListProvider), isA<AsyncLoading<List<User>>>());
    expect(await container.read(userListProvider.future), users);
  });

  test('retry loads users after an error', () async {
    final repository = _MockUserRepository();
    var attempt = 0;
    when(repository.getUsers).thenAnswer((_) async {
      attempt += 1;
      if (attempt == 1) {
        throw Exception('offline');
      }
      return users;
    });
    final container = ProviderContainer.test(
      overrides: [userRepositoryProvider.overrideWithValue(repository)],
    );

    await expectLater(
      container.read(userListProvider.future),
      throwsA(isA<Exception>()),
    );
    expect(container.read(userListProvider).hasError, isTrue);

    await container.read(userListProvider.notifier).retry();

    expect(container.read(userListProvider).value, users);
  });
}
