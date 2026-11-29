import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/profile/data/fake_profile_repository.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';

void main() {
  test('returns a profile and includes a fork', () async {
    final repository = FakeProfileRepository();
    final profileFuture = repository.getProfile('mojombo');
    final reposFuture = repository.getRepositories('mojombo');
    final profile = await profileFuture;
    final repos = await reposFuture;

    expect(profile.login, 'mojombo');
    expect(profile.name, 'Tom Preston-Werner');
    expect(repos.where((repo) => repo.isFork), isNotEmpty);
  });

  test('overlapping calls both complete', () {
    final repository = FakeProfileRepository();
    late UserProfile first;
    late UserProfile second;

    fakeAsync((async) {
      unawaited(
        repository.getProfile('mojombo').then((value) => first = value),
      );
      unawaited(
        repository.getProfile('defunkt').then((value) => second = value),
      );
      async.elapse(const Duration(milliseconds: 800));
    });

    expect(first.name, 'Tom Preston-Werner');
    expect(second.name, isNull);
    expect(second.login, 'defunkt');
  });

  test('provider builds the fake repository', () {
    final container = ProviderContainer.test();

    expect(
      container.read(profileRepositoryProvider),
      isA<FakeProfileRepository>(),
    );
  });
}
