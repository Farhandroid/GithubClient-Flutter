import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_header.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/offline_cache_manager.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/rendered_text.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  const profile = UserProfile(
    login: 'mojombo',
    name: 'Tom Preston-Werner',
    avatarUrl: 'https://example.com/1',
    bio: 'GitHub cofounder.',
    followers: 24000,
    following: 11,
    publicRepos: 62,
  );
  final overrides = [
    userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
  ];

  testWidgets('shows the name, login, bio and compact stats', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: profile)),
      overrides: overrides,
    );

    expect(find.text('Tom Preston-Werner'), findsOneWidget);
    expect(find.text('@mojombo'), findsOneWidget);
    expect(find.text('GitHub cofounder.'), findsOneWidget);
    expect(find.text('24k'), findsOneWidget);
    expect(find.text('11'), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.profileFollowers(24000)), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
  });

  for (final (textScale, nameLines, bioLines) in [
    (1.0, 1, 3),
    (2.0, 2, null),
  ]) {
    final percent = (textScale * 100).round();
    testWidgets('at $percent% text the name takes up to $nameLines line(s) '
        'and the bio up to ${bioLines ?? 'any number of'} lines', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const longProfile = UserProfile(
        login: 'mojombo-with-a-very-long-login-name',
        name: 'Tom Preston-Werner of the Very Long Display Name Family',
        avatarUrl: 'https://example.com/1',
        bio:
            'GitHub cofounder and maker of many open source tools, '
            'from Jekyll to TOML. Author of Semantic Versioning, and a '
            'long time writer about software, open source and building '
            'teams that ship. Lives in California with too many books.',
        followers: 1,
        following: 1,
        publicRepos: 1,
      );

      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(
            child: ProfileHeader(profile: longProfile),
          ),
        ),
        overrides: overrides,
      );

      final name = find.text(longProfile.name!);
      final login = find.text('@${longProfile.login}');
      final bio = find.text(longProfile.bio!);
      expect(renderedParagraph(tester, name).maxLines, nameLines);
      expect(renderedLineCount(tester, name), nameLines);
      expect(renderedParagraph(tester, login).maxLines, nameLines);
      expect(renderedParagraph(tester, bio).maxLines, bioLines);
      expect(
        renderedParagraph(tester, bio).didExceedMaxLines,
        bioLines != null,
      );
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('the name is a heading that does not name the route', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: profile)),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.text('Tom Preston-Werner')),
      isSemantics(
        label: 'Tom Preston-Werner',
        isHeader: true,
        namesRoute: false,
      ),
    );
  });

  testWidgets('the avatar is decorative', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: profile)),
      overrides: overrides,
    );

    expect(find.text('M'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r'(^|\n)M($|\n)')), findsNothing);
    expect(find.bySemanticsLabel(RegExp('Avatar')), findsNothing);
  });

  testWidgets('uses the login when the name is missing', (tester) async {
    const unnamed = UserProfile(
      login: 'defunkt',
      name: null,
      avatarUrl: 'https://example.com/2',
      bio: null,
      followers: 1,
      following: 1,
      publicRepos: 1,
    );
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: unnamed)),
      overrides: overrides,
    );

    expect(find.text('defunkt'), findsWidgets);
    expect(find.text('@defunkt'), findsOneWidget);
    expect(find.text('GitHub cofounder.'), findsNothing);
  });

  testWidgets('puts the three stats side by side in one card', (tester) async {
    tester.view
      ..physicalSize = const Size(412, 915)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpApp(
      const Scaffold(body: ProfileHeader(profile: profile)),
      overrides: overrides,
    );

    expect(tester.widget(find.byKey(profileStatsKey)), isA<SurfaceCard>());
    expect(find.byType(VerticalDivider), findsNWidgets(2));
    final followers = tester.getCenter(find.text('24k'));
    final following = tester.getCenter(find.text('11'));
    final repos = tester.getCenter(find.text('62'));
    expect(followers.dy, following.dy);
    expect(following.dy, repos.dy);
    expect(followers.dx, lessThan(following.dx));
    expect(following.dx, lessThan(repos.dx));
    expect(find.text(l10n.profileStatFollowers), findsOneWidget);
    expect(find.text(l10n.profileStatFollowing), findsOneWidget);
    expect(find.text(l10n.profileStatRepositories), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.profileFollowing(11)), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.profileRepositories(62)), findsOneWidget);
  });

  testWidgets('stacks the stats when large text would not fit', (tester) async {
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpApp(
      const Scaffold(
        body: SingleChildScrollView(child: ProfileHeader(profile: profile)),
      ),
      overrides: overrides,
    );

    expect(find.byType(VerticalDivider), findsNothing);
    final followers = tester.getCenter(find.text('24k'));
    final following = tester.getCenter(find.text('11'));
    expect(following.dy, greaterThan(followers.dy));
    expect(tester.takeException(), isNull);
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name header is centered with a rounded, ringed avatar', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(
          body: SingleChildScrollView(child: ProfileHeader(profile: profile)),
        ),
        overrides: overrides,
        themeMode: mode,
      );

      final avatar = tester.widget<UserAvatar>(find.byType(UserAvatar));
      expect(avatar.radius, AppRadius.xl);
      expect(avatar.size, AppSizes.avatarProfile);
      final ring =
          tester
                  .widget<DecoratedBox>(
                    find
                        .ancestor(
                          of: find.byType(UserAvatar),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(ring.color, theme.colorScheme.surfaceContainerLow);
      expect(
        tester.widget<Text>(find.text('Tom Preston-Werner')).textAlign,
        TextAlign.center,
      );
      final number = tester.widget<Text>(find.text('24k'));
      expect(
        number.style?.fontFamily,
        theme.extension<AppTextStyles>()!.statValue.fontFamily,
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }
}
