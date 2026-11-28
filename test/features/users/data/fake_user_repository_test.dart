import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/users/data/fake_user_repository.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';

void main() {
  test('returns twelve GitHub users', () async {
    final users = await FakeUserRepository().getUsers();

    expect(users, hasLength(12));
    expect(users.first.login, 'mojombo');
    expect(
      users.first.avatarUrl,
      'https://avatars.githubusercontent.com/u/1?v=4',
    );
    expect(users.last.login, 'technoweenie');
    expect(users.map((user) => user.id).toSet(), hasLength(12));
  });

  test('overlapping calls both complete', () {
    final repository = FakeUserRepository();
    late List<User> first;
    late List<User> second;

    fakeAsync((async) {
      unawaited(repository.getUsers().then((users) => first = users));
      unawaited(repository.getUsers().then((users) => second = users));
      async.elapse(const Duration(milliseconds: 800));
    });

    expect(first, hasLength(12));
    expect(second, hasLength(12));
  });

  test('provider builds the fake repository', () {
    final container = ProviderContainer.test();

    expect(container.read(userRepositoryProvider), isA<FakeUserRepository>());
  });
}
