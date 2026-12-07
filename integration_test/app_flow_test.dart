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
import 'package:integration_test/integration_test.dart';
import 'package:webview_flutter_platform_interface/webview_flutter_platform_interface.dart';

import '../test/features/repo_detail/fake_webview_platform.dart';
import '../test/helpers/accessibility_guidelines.dart';
import '../test/helpers/offline_cache_manager.dart';

const _transition = Duration(milliseconds: 400);

/// The tap target and label guidelines, and English labels. Text contrast
/// is checked by the widget-test matrix instead: on the Android emulator it
/// sampled backdrop pixels instead of the text and failed on readable text.
Future<void> expectMeetsDeviceGuidelines(WidgetTester tester) async {
  expect(tester.takeException(), isNull);
  await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
  await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
  await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
  expectLabelsMarkedEnglish(tester);
}

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  final l10n = lookupAppLocalizations(const Locale('en'));

  testWidgets('list → profile → repository → back, accessible on each screen', (
    tester,
  ) async {
    final webViews = FakeWebViewPlatform();
    WebViewPlatform.instance = webViews;
    final users = _FakeUserRepository();
    final profiles = _FakeProfileRepository();

    List<String> routeNames() {
      return find.semantics
          .byFlag(SemanticsFlag.namesRoute)
          .evaluate()
          .where((node) => !node.getSemanticsData().flagsCollection.isHidden)
          .map((node) => node.label)
          .toList();
    }

    Future<void> goBack(Type screen) async {
      await tester.tap(
        find
            .descendant(
              of: find.byType(screen),
              matching: find.byType(SoftIconButton),
            )
            .first,
      );
      await tester.pump();
      await tester.pump();
      await tester.pump(const Duration(seconds: 1));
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
    await tester.pump(_transition);

    expect(find.text('mojombo'), findsOneWidget);
    expect(routeNames(), [l10n.userListTitle]);
    await expectMeetsDeviceGuidelines(tester);

    await tester.tap(find.text('mojombo'));
    await tester.pump();
    await tester.pump();
    await tester.pump(_transition);

    expect(find.byType(ProfileScreen), findsOneWidget);
    expect(find.byType(RepoCard), findsOneWidget);
    expect(routeNames(), [l10n.profileScreenName('mojombo')]);
    await expectMeetsDeviceGuidelines(tester);

    await tester.tap(find.byType(RepoCard));
    await tester.pump();
    await tester.pump(_transition);
    webViews.delegate!.onPageFinished!.call('https://github.com/mojombo/god');
    await tester.pump();
    await tester.pump(_transition);

    expect(find.byType(RepoDetailScreen), findsOneWidget);
    expect(
      webViews.controller?.loaded,
      Uri.parse('https://github.com/mojombo/god'),
    );
    expect(routeNames(), ['god\nmojombo']);
    await expectMeetsDeviceGuidelines(tester);

    await goBack(RepoDetailScreen);
    expect(find.byType(RepoDetailScreen), findsNothing);
    expect(routeNames(), [l10n.profileScreenName('mojombo')]);

    await goBack(ProfileScreen);
    expect(find.byType(ProfileScreen), findsNothing);
    expect(routeNames(), [l10n.userListTitle]);
    await expectMeetsDeviceGuidelines(tester);

    expect(users.fetchCount, 1);
    expect(profiles.fetchedLogins, ['mojombo']);
  });
}

final class _FakeUserRepository implements UserRepository {
  int fetchCount = 0;

  @override
  Future<UserPage> getUsers({required int? since}) async {
    fetchCount++;
    return const UserPage(
      users: [
        User(id: 1, login: 'mojombo', avatarUrl: 'https://example.com/1'),
      ],
      nextSince: null,
    );
  }
}

final class _FakeProfileRepository implements ProfileRepository {
  final List<String> fetchedLogins = [];

  @override
  Future<ProfileDetails> getProfileDetails(String login) async {
    fetchedLogins.add(login);
    return ProfileDetails(
      profile: UserProfile(
        login: login,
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
  }
}
