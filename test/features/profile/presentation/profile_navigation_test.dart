import 'dart:async';
import 'dart:ui';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app.dart';
import 'package:github_client_flutter/core/widgets/soft_icon_button.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/profile_screen.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:github_client_flutter/features/repo_detail/presentation/repo_detail_screen.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../../../helpers/offline_cache_manager.dart';
import '../../repo_detail/fake_webview_platform.dart';

class _MockUsers extends Mock implements UserRepository;

class _MockProfiles extends Mock implements ProfileRepository;

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    WebViewPlatform.instance = FakeWebViewPlatform();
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
    when(() => profiles.getProfileDetails(any())).thenAnswer(
      (_) async => ProfileDetails(
        profile: const UserProfile(
          login: 'mojombo',
          name: 'Tom Preston-Werner',
          avatarUrl: 'https://example.com/1',
          bio: null,
          followers: 1,
          following: 1,
          publicRepos: 1,
        ),
        repositories: [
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
      ),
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

    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.text('god'), findsOneWidget);
    await tester.tap(find.byType(RepoCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(RepoDetailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a repository card opens that repository', (tester) async {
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
    when(() => profiles.getProfileDetails(any())).thenAnswer(
      (_) async => ProfileDetails(
        profile: const UserProfile(
          login: 'mojombo',
          name: 'Tom Preston-Werner',
          avatarUrl: 'https://example.com/1',
          bio: null,
          followers: 1,
          following: 1,
          publicRepos: 1,
        ),
        repositories: [
          Repository(
            id: 1,
            name: 'god',
            description: null,
            language: 'Ruby',
            stars: 2,
            updatedAt: DateTime.utc(2025, 3, 2),
            isFork: false,
            htmlUrl: 'https://evil.example/not-used',
          ),
        ],
      ),
    );
    tester.view
      ..physicalSize = const Size(1280, 800)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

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
    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RepoCard), findsOneWidget);
    final card = tester.getSemantics(find.byType(RepoCard));
    expect(card, isSemantics(isButton: true));
    expect(card.label, startsWith('god, 2 stars, written in Ruby. Updated '));
    expect(card.label, endsWith('. Opens repository.'));
    await tester.tap(find.byType(RepoCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byType(RepoDetailScreen), findsOneWidget);
    expect(find.byTooltip(l10n.repoDetailOpenInBrowser), findsOneWidget);
    final platform = WebViewPlatform.instance! as FakeWebViewPlatform;
    expect(
      platform.controller?.loaded,
      Uri.parse('https://github.com/mojombo/god'),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the back button returns to the user list', (tester) async {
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
    when(() => profiles.getProfileDetails(any())).thenAnswer(
      (_) async => const ProfileDetails(
        profile: UserProfile(
          login: 'mojombo',
          name: 'Tom Preston-Werner',
          avatarUrl: 'https://example.com/1',
          bio: null,
          followers: 1,
          following: 1,
          publicRepos: 0,
        ),
        repositories: [],
      ),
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
    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final back = find.byTooltip(
      MaterialLocalizations.of(tester.element(find.byType(ProfileScreen)))
          .backButtonTooltip,
    );
    expect(back, findsOneWidget);
    expect(
      tester.getSize(back).height,
      greaterThanOrEqualTo(kMinInteractiveDimension),
    );
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    await tester.tap(back);
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));

    expect(find.byType(ProfileScreen), findsNothing);
    expect(find.text('mojombo'), findsOneWidget);
    verify(() => users.getUsers(since: any(named: 'since'))).called(1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('each screen names its route, also after going back', (
    tester,
  ) async {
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
    final details = Completer<ProfileDetails>();
    when(() => profiles.getProfileDetails(any()))
        .thenAnswer((_) => details.future);
    final loadedDetails = ProfileDetails(
      profile: const UserProfile(
        login: 'mojombo',
        name: 'Tom Preston-Werner',
        avatarUrl: 'https://example.com/1',
        bio: null,
        followers: 1,
        following: 1,
        publicRepos: 1,
      ),
      repositories: [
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

    List<String> routeNames() {
      return find.semantics
          .byFlag(SemanticsFlag.namesRoute)
          .evaluate()
          .where((node) => !node.getSemanticsData().flagsCollection.isHidden)
          .map((node) => node.label)
          .toList();
    }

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
    expect(routeNames(), [l10n.userListTitle]);

    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(routeNames(), [l10n.profileScreenName('mojombo')]);

    details.complete(loadedDetails);
    await tester.pump();
    expect(routeNames(), [l10n.profileScreenName('mojombo')]);

    await tester.tap(find.byType(RepoCard));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(routeNames(), ['god\nmojombo']);

    await tester.tap(
      find
          .descendant(
            of: find.byType(RepoDetailScreen),
            matching: find.byType(SoftIconButton),
          )
          .first,
    );
    await tester.pump();
    await tester.pump();
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(RepoDetailScreen), findsNothing);
    expect(routeNames(), [l10n.profileScreenName('mojombo')]);
  });
}
