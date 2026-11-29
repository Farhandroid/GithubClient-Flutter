import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/profile_screen.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/offline_cache_manager.dart';

class _MockUsers extends Mock implements UserRepository;

class _MockProfiles extends Mock implements ProfileRepository;

void main() {
  setUpAll(() {
    registerFallbackValue('');
  });

  testWidgets('a user row opens that profile', (tester) async {
    final users = _MockUsers();
    final profiles = _MockProfiles();
    when(() => users.getUsers(since: any(named: 'since'))).thenAnswer(
      (_) async => const UserPage(
        users: [
          User(id: 1, login: 'mojombo', avatarUrl: 'https://example.com/1'),
        ],
        nextSince: null,
      ),
    );
    when(() => profiles.getProfile(any())).thenAnswer(
      (_) async => const UserProfile(
        login: 'mojombo',
        name: 'Tom Preston-Werner',
        avatarUrl: 'https://example.com/1',
        bio: null,
        followers: 1,
        following: 1,
        publicRepos: 1,
      ),
    );
    when(() => profiles.getRepositories(any())).thenAnswer(
      (_) async => [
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
      ],
    );

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          userRepositoryProvider.overrideWithValue(users),
          profileRepositoryProvider.overrideWithValue(profiles),
          userAvatarCacheManagerProvider.overrideWithValue(
            OfflineCacheManager(),
          ),
        ],
        child: const App(),
      ),
    );
    await tester.pump();

    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump();

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('god'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
