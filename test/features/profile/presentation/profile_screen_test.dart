import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:github_client_flutter/features/profile/data/profile_repository_provider.dart';
import 'package:github_client_flutter/features/profile/domain/profile_details.dart';
import 'package:github_client_flutter/features/profile/domain/profile_repository.dart';
import 'package:github_client_flutter/features/profile/domain/repository.dart';
import 'package:github_client_flutter/features/profile/domain/user_profile.dart';
import 'package:github_client_flutter/features/profile/presentation/profile_screen.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_header.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/profile_skeleton.dart';
import 'package:github_client_flutter/features/profile/presentation/widgets/repo_card.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility_guidelines.dart';
import '../../../helpers/offline_cache_manager.dart';
import '../../../helpers/pump_app.dart';

class _MockProfileRepository extends Mock implements ProfileRepository;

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
  final repositories = [
    Repository(
      id: 1,
      name: 'god',
      description: 'Process monitoring.',
      language: 'Ruby',
      stars: 2200,
      updatedAt: DateTime.utc(2025, 3, 2),
      isFork: false,
      htmlUrl: 'https://github.com/mojombo/god',
    ),
    Repository(
      id: 3,
      name: 'grit',
      description: null,
      language: null,
      stars: 1,
      updatedAt: DateTime.utc(2024, 6),
      isFork: false,
      htmlUrl: 'https://github.com/mojombo/grit',
    ),
  ];

  late _MockProfileRepository repository;

  setUpAll(() {
    registerFallbackValue('');
  });

  setUp(() {
    repository = _MockProfileRepository();
  });

  List<Override> overrides() {
    return [
      profileRepositoryProvider.overrideWithValue(repository),
      userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
    ];
  }

  Future<void> pumpScreen(
    WidgetTester tester, {
    ThemeMode themeMode = ThemeMode.light,
    Size? size,
  }) async {
    if (size != null) {
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
    }
    await tester.pumpApp(
      const ProfileScreen(login: 'mojombo'),
      overrides: overrides(),
      themeMode: themeMode,
    );
  }

  void stubSuccess() {
    when(() => repository.getProfileDetails(any())).thenAnswer(
      (_) async => ProfileDetails(profile: profile, repositories: repositories),
    );
  }

  testWidgets('shows a loading skeleton first', (tester) async {
    final pending = Completer<ProfileDetails>();
    when(() => repository.getProfileDetails(any()))
        .thenAnswer((_) => pending.future);

    await pumpScreen(tester);

    expect(
      tester.getSemantics(find.byType(ProfileSkeleton)),
      isSemantics(label: l10n.profileLoading('mojombo'), namesRoute: false),
    );
    expect(find.byType(ProfileHeader), findsNothing);
  });

  group('names the route with the login in every state', () {
    final failures = <String, ApiFailure>{
      'error': const NetworkFailure(),
      'not found': const NotFoundFailure(),
      'rate limit': RateLimitedFailure(
        DateTime.now().add(const Duration(minutes: 5)),
      ),
    };
    final stubs = <String, void Function()>{
      'loading': () =>
          when(() => repository.getProfileDetails(any()))
              .thenAnswer((_) => Completer<ProfileDetails>().future),
      'loaded': stubSuccess,
      for (final MapEntry(key: state, value: failure) in failures.entries)
        state: () =>
            when(() => repository.getProfileDetails(any()))
                .thenAnswer((_) => Future.error(failure)),
    };
    for (final MapEntry(key: state, value: stub) in stubs.entries) {
      testWidgets(state, (tester) async {
        stub();

        await pumpScreen(tester);
        await tester.pump();

        expect(
          find.semantics.byLabel(l10n.profileScreenName('mojombo')),
          findsOne,
        );
        expect(
          tester.getSemantics(
            find.bySemanticsLabel(l10n.profileScreenName('mojombo')),
          ),
          isSemantics(
            label: l10n.profileScreenName('mojombo'),
            namesRoute: true,
          ),
        );
        expect(find.text(l10n.profileScreenName('mojombo')), findsNothing);
      });
    }
  });

  testWidgets('shows the profile and the repositories', (tester) async {
    stubSuccess();

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text('Tom Preston-Werner'), findsOneWidget);
    expect(find.text('god'), findsOneWidget);
    expect(find.text('grit'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws over the backdrop with grouped repositories', (
    tester,
  ) async {
    stubSuccess();
    await pumpScreen(tester, size: const Size(412, 915));
    await tester.pump();

    expect(find.byType(AppBar), findsNothing);
    expect(
      tester.widget<PageBackdrop>(find.byType(PageBackdrop)).glowAlignment,
      Alignment.topCenter,
    );
    expect(find.byType(DecoratedSliver), findsOneWidget);
    final cards = tester.widgetList<RepoCard>(find.byType(RepoCard)).toList();
    expect(cards, hasLength(2));
    expect(cards.first.showDivider, isTrue);
    expect(cards.last.showDivider, isFalse);
    expect(
      cards.first.borderRadius,
      const BorderRadius.vertical(top: Radius.circular(AppRadius.lg)),
    );
    expect(
      cards.last.borderRadius,
      const BorderRadius.vertical(bottom: Radius.circular(AppRadius.lg)),
    );
    await tester.scrollUntilVisible(
      find.text(l10n.profileListEndMessage('mojombo')),
      200,
    );
    expect(find.text(l10n.profileListEndTitle), findsOneWidget);
  });

  testWidgets('a single repository gets all four corners and no divider', (
    tester,
  ) async {
    when(() => repository.getProfileDetails(any())).thenAnswer(
      (_) async =>
          ProfileDetails(profile: profile, repositories: [repositories.first]),
    );
    await pumpScreen(tester);
    await tester.pump();

    final card = tester.widget<RepoCard>(find.byType(RepoCard));
    expect(card.showDivider, isFalse);
    expect(card.borderRadius, BorderRadius.circular(AppRadius.lg));
  });

  testWidgets('moves the night glow beside the header on wide windows', (
    tester,
  ) async {
    stubSuccess();
    await pumpScreen(
      tester,
      themeMode: ThemeMode.dark,
      size: const Size(1280, 800),
    );
    await tester.pump();

    expect(
      tester.widget<PageBackdrop>(find.byType(PageBackdrop)).glowAlignment,
      AlignmentDirectional.topStart,
    );
  });

  testWidgets('hides the back button when there is nowhere to go back to', (
    tester,
  ) async {
    stubSuccess();
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byIcon(Icons.chevron_left_rounded), findsNothing);
  });

  testWidgets('the end of the list clears the home indicator', (tester) async {
    stubSuccess();
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();

    expect(tester.widget<SafeArea>(find.byType(SafeArea)).bottom, isFalse);
    await tester.drag(find.byType(Scrollable).first, const Offset(0, -4000));
    await tester.pump();
    final end = tester.getRect(
      find.text(l10n.profileListEndMessage('mojombo')),
    );
    expect(end.bottom, lessThanOrEqualTo(874 - 34));
  });

  testWidgets('error and not-found fit a landscape phone at 200% text', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final failure in const [NetworkFailure(), NotFoundFailure()]) {
      when(() => repository.getProfileDetails(any())).thenThrow(failure);
      for (final size in const [Size(915, 412), Size(360, 640)]) {
        await tester.pumpWidget(const SizedBox.shrink());
        await pumpScreen(tester, size: size);
        await tester.pump();

        expect(tester.takeException(), isNull, reason: '$failure at $size');
      }
    }
  });

  testWidgets('loaded profile fits every size and theme at 200% text', (
    tester,
  ) async {
    stubSuccess();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      for (final size in const [
        Size(360, 640),
        Size(412, 915),
        Size(915, 412),
        Size(1280, 800),
      ]) {
        await pumpScreen(tester, themeMode: themeMode, size: size);
        await tester.pump();

        expect(find.byType(ProfileHeader), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('shows the empty repository state', (tester) async {
    when(() => repository.getProfileDetails(any())).thenAnswer(
      (_) async => const ProfileDetails(profile: profile, repositories: []),
    );

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.profileNoRepositories('mojombo')), findsOneWidget);
    expect(find.byType(RepoCard), findsNothing);
    expect(find.text(l10n.profileListEndTitle), findsNothing);
  });

  testWidgets('the empty repository state fits every size at 200% text', (
    tester,
  ) async {
    when(() => repository.getProfileDetails(any())).thenAnswer(
      (_) async => const ProfileDetails(profile: profile, repositories: []),
    );
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final size in const [Size(360, 640), Size(915, 412)]) {
      await pumpScreen(tester, size: size);
      await tester.pump();
      await tester.ensureVisible(
        find.text(l10n.profileNoRepositories('mojombo'), skipOffstage: false),
      );
      await tester.pump();

      expect(find.text(l10n.profileNoRepositories('mojombo')), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  for (final (mayHaveMore, expected) in [
    (false, findsOneWidget),
    (true, findsNothing),
  ]) {
    testWidgets(
      'the end-of-list note when mayHaveMoreRepositories is $mayHaveMore',
      (tester) async {
        when(() => repository.getProfileDetails(any())).thenAnswer(
          (_) async => ProfileDetails(
            profile: profile,
            repositories: repositories,
            mayHaveMoreRepositories: mayHaveMore,
          ),
        );

        await pumpScreen(tester, size: const Size(400, 2400));
        await tester.pump();

        expect(find.byType(ProfileHeader), findsOneWidget);
        expect(find.text(l10n.profileListEndTitle), expected);
      },
    );
  }

  testWidgets('retries after an error', (tester) async {
    var attempt = 0;
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      attempt += 1;
      if (attempt == 1) {
        throw const NetworkFailure();
      }
      return ProfileDetails(profile: profile, repositories: repositories);
    });

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.profileLoadError), findsOneWidget);
    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();
    await tester.pump();

    expect(find.text('god'), findsOneWidget);
    expect(find.text(l10n.profileLoadError), findsNothing);
  });

  testWidgets('shows a not-found message without retry', (tester) async {
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      throw const NotFoundFailure();
    });

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.profileNotFound('mojombo')), findsOneWidget);
    expect(find.text(l10n.profileLoadError), findsNothing);
    expect(find.byType(FilledButton), findsNothing);
  });

  testWidgets('counts down a rate limit and retries after the reset', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 6, 15, 12);
    var attempt = 0;
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      attempt += 1;
      if (attempt == 1) {
        throw RateLimitedFailure(now.add(const Duration(minutes: 2)));
      }
      return ProfileDetails(profile: profile, repositories: repositories);
    });

    await tester.pumpApp(
      const ProfileScreen(login: 'mojombo'),
      overrides: [...overrides(), clockProvider.overrideWithValue(() => now)],
    );
    await tester.pump();

    expect(find.text(l10n.stateRateLimitMessage(2)), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(l10n.stateRateLimitMessage(1)), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );

    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(l10n.stateRateLimitReady), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();
    await tester.pump();

    expect(find.text('god'), findsOneWidget);
    expect(find.byType(RateLimitRecovery), findsNothing);
  });

  testWidgets('cancels the profile rate-limit timer when disposed', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 6, 15, 12);
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      throw RateLimitedFailure(now.add(const Duration(minutes: 5)));
    });

    await tester.pumpApp(
      const ProfileScreen(login: 'mojombo'),
      overrides: [...overrides(), clockProvider.overrideWithValue(() => now)],
    );
    await tester.pump();
    expect(find.byType(RateLimitRecovery), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 5));

    expect(tester.takeException(), isNull);
  });

  testWidgets('does not start a timer when the profile is not rate limited', (
    tester,
  ) async {
    stubSuccess();

    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(RateLimitRecovery), findsNothing);
    await tester.pump(const Duration(minutes: 3));

    verify(() => repository.getProfileDetails(any())).called(1);
    expect(find.text('god'), findsOneWidget);
  });

  testWidgets('puts the header beside the repos on a wide window', (
    tester,
  ) async {
    stubSuccess();
    const sizes = <(Size, bool)>[
      (Size(360, 640), false),
      (Size(412, 915), false),
      (Size(915, 412), true),
      (Size(1280, 800), true),
    ];

    for (final (size, expanded) in sizes) {
      await pumpScreen(tester, size: size);
      await tester.pump();

      expect(find.text('god'), findsOneWidget);
      final header = tester.getTopLeft(find.byType(ProfileHeader));
      final card = tester.getTopLeft(find.text('god'));
      if (expanded) {
        expect(card.dx, greaterThan(header.dx));
      } else {
        expect(card.dy, greaterThan(header.dy));
      }
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('landscape and 200% text scroll to the header and first repo', (
    tester,
  ) async {
    stubSuccess();
    tester.view
      ..physicalSize = const Size(915, 412)
      ..devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpScreen(tester);
    await tester.pump();

    await tester.scrollUntilVisible(
      find.text('Tom Preston-Werner'),
      200,
      scrollable: find.descendant(
        of: find.byType(SingleChildScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    await tester.scrollUntilVisible(
      find.text('god'),
      200,
      scrollable: find.descendant(
        of: find.byKey(const PageStorageKey<String>('profile-repos')),
        matching: find.byType(Scrollable),
      ),
    );

    expect(find.text('Tom Preston-Werner'), findsOneWidget);
    expect(find.text('god'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('light, dark, and 200% text do not overflow', (tester) async {
    stubSuccess();
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      await pumpScreen(tester, themeMode: themeMode);
      await tester.pump();
      expect(tester.takeException(), isNull);
    }

    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await pumpScreen(tester);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('resizing does not fetch again and keeps the scroll offset', (
    tester,
  ) async {
    when(() => repository.getProfileDetails(any())).thenAnswer((_) async {
      return ProfileDetails(
        profile: profile,
        repositories: [
          for (var index = 0; index < 30; index++)
            Repository(
              id: index,
              name: 'repo-$index',
              description: 'Description $index',
              language: 'Dart',
              stars: index,
              updatedAt: DateTime.utc(2025, 1, index + 1),
              isFork: false,
              htmlUrl: 'https://github.com/mojombo/repo-$index',
            ),
        ],
      );
    });
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();
    await tester.drag(
      find.byKey(const PageStorageKey<String>('profile-repos')),
      const Offset(0, -400),
    );
    await tester.pump();
    final before = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;

    tester.view.physicalSize = const Size(640, 360);
    await tester.pump();

    final after = tester
        .state<ScrollableState>(find.byType(Scrollable))
        .position
        .pixels;
    expect(before, greaterThan(0));
    expect(after, before);
    verify(() => repository.getProfileDetails(any())).called(1);
    expect(tester.takeException(), isNull);
  });

  void stubPending() {
    final pending = Completer<ProfileDetails>();
    when(() => repository.getProfileDetails(any()))
        .thenAnswer((_) => pending.future);
  }

  testWidgets('the profile skeleton matches each window size', (tester) async {
    stubPending();
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const sizes = [
      Size(360, 640),
      Size(700, 800),
      Size(915, 412),
      Size(1280, 800),
    ];

    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      for (final size in sizes) {
        await pumpScreen(tester, themeMode: themeMode, size: size);
        expect(find.byType(ProfileSkeleton), findsOneWidget);
        expect(find.byType(Shimmer), findsOneWidget);
        expect(
          find.bySemanticsLabel(l10n.profileLoading('mojombo')),
          findsOneWidget,
        );
        expect(find.byType(ProfileHeader), findsNothing);
        final avatarBone = find.byWidgetPredicate(
          (widget) =>
              widget is SkeletonBox && widget.width == AppSizes.avatarProfile,
        );
        expect(tester.widget<SkeletonBox>(avatarBone).radius, AppRadius.xl);
        final context = tester.element(avatarBone);
        final expected = Theme.of(context).colorScheme.surfaceContainerHigh;
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: avatarBone,
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        expect(decoration.color, expected);
        final headerBox = tester.getRect(find.byKey(profileSkeletonHeaderKey));
        expect(tester.getCenter(avatarBone).dx, headerBox.center.dx);
        expect(
          tester.getSize(find.byKey(profileSkeletonStatsKey)).width,
          headerBox.width,
        );
        final header = tester.getTopLeft(find.byKey(profileSkeletonHeaderKey));
        final cards = tester.getTopLeft(find.byKey(profileSkeletonCardsKey));
        if (size.width >= 840) {
          expect(header.dx, lessThan(cards.dx));
          expect(
            tester.getSize(find.byKey(profileSkeletonHeaderKey)).width,
            lessThan(tester.getSize(find.byKey(profileSkeletonCardsKey)).width),
          );
        } else {
          expect(header.dy, lessThan(cards.dy));
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('the profile skeleton is still when motion is reduced', (
    tester,
  ) async {
    stubPending();
    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          darkTheme: AppTheme.dark(),
          home: Builder(
            builder: (context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const ProfileScreen(login: 'mojombo'),
              );
            },
          ),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.light(),
        ),
      ),
    );

    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(ProfileSkeleton), findsOneWidget);
    expect(
      find.bySemanticsLabel(l10n.profileLoading('mojombo')),
      findsOneWidget,
    );
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  group('accessibility', () {
    void stubDetails(Future<ProfileDetails> Function() answer) {
      when(() => repository.getProfileDetails(any()))
          .thenAnswer((_) => answer());
    }

    Future<void> pumpState(WidgetTester tester, ThemeMode themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      await tester.pump();
    }

    testAccessibilityGuidelines('loading', (tester, themeMode) async {
      stubDetails(() => Completer<ProfileDetails>().future);
      await pumpState(tester, themeMode);
      expect(
        find.bySemanticsLabel(l10n.profileLoading('mojombo')),
        findsOneWidget,
      );
    });

    testAccessibilityGuidelines('loaded', (tester, themeMode) async {
      stubDetails(
        () async =>
            ProfileDetails(profile: profile, repositories: repositories),
      );
      await pumpState(tester, themeMode);
      expect(find.byType(ProfileHeader), findsOneWidget);
    });

    testAccessibilityGuidelines('no repositories', (tester, themeMode) async {
      stubDetails(
        () async => const ProfileDetails(profile: profile, repositories: []),
      );
      await pumpState(tester, themeMode);
      expect(find.byType(ProfileHeader), findsOneWidget);
      expect(find.byType(RepoCard), findsNothing);
    });

    testAccessibilityGuidelines('error', (tester, themeMode) async {
      stubDetails(() => Future.error(const NetworkFailure()));
      await pumpState(tester, themeMode);
      expect(find.text(l10n.profileLoadError), findsOneWidget);
    });

    testAccessibilityGuidelines('not found', (tester, themeMode) async {
      stubDetails(() => Future.error(const NotFoundFailure()));
      await pumpState(tester, themeMode);
      expect(find.text(l10n.profileNotFound('mojombo')), findsOneWidget);
    });

    testAccessibilityGuidelines('rate limit', (tester, themeMode) async {
      stubDetails(
        () => Future.error(
          RateLimitedFailure(DateTime.now().add(const Duration(minutes: 5))),
        ),
      );
      await pumpState(tester, themeMode);
      expect(find.text(l10n.stateRateLimitMessage(5)), findsOneWidget);
    });
  });
}
