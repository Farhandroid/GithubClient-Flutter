import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/user_profile_notifier.dart';
import 'package:mocktail/mocktail.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

void main() {
  const profile = UserProfile(
    login: 'mojombo',
    name: 'Tom Preston-Werner',
    avatarUrl: 'https://example.com/1',
    bio: 'GitHub cofounder.',
    followers: 1,
    following: 2,
    publicRepos: 3,
  );
  final repositories = [
    Repository(
      id: 1,
      name: 'god',
      description: null,
      language: 'Ruby',
      stars: 2,
      updatedAt: DateTime.utc(2025, 3, 2),
      isFork: false,
      htmlUrl: 'https://github.com/mojombo/god',
    ),
  ];

  setUpAll(() {
    registerFallbackValue('');
  });

  test('loads a profile', () async {
    final repository = _MockProfileRepository();
    when(() => repository.getProfileDetails(any())).thenAnswer(
      (_) async => ProfileDetails(profile: profile, repositories: repositories),
    );
    final container = ProviderContainer.test(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );

    expect(
      container.read(userProfileProvider('mojombo')),
      isA<AsyncLoading<dynamic>>(),
    );
    final details = await container.read(userProfileProvider('mojombo').future);
    expect(details.profile.login, 'mojombo');
    expect(details.repositories.single.name, 'god');
  });

  test('retry loads a profile after an error', () async {
    final repository = _MockProfileRepository();
    var attempt = 0;
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      attempt += 1;
      if (attempt == 1) {
        throw Exception('offline');
      }
      return ProfileDetails(profile: profile, repositories: repositories);
    });
    final container = ProviderContainer.test(
      overrides: [profileRepositoryProvider.overrideWithValue(repository)],
    );

    await expectLater(
      container.read(userProfileProvider('mojombo').future),
      throwsA(isA<Exception>()),
    );
    expect(container.read(userProfileProvider('mojombo')).hasError, isTrue);

    await container.read(userProfileProvider('mojombo').notifier).retry();

    expect(
      container.read(userProfileProvider('mojombo')).value?.profile.login,
      'mojombo',
    );
  });
}
