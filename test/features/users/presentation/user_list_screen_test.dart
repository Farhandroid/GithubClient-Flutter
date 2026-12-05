import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/core/widgets/page_backdrop.dart';
import 'package:github_client_flutter/core/widgets/rate_limit_recovery.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_page.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_screen.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_header.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/accessibility_guidelines.dart';
import '../../../helpers/offline_cache_manager.dart';
import '../../../helpers/pump_app.dart';

class _MockUserRepository extends Mock implements UserRepository;

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final avatarBones = find.byWidgetPredicate(
    (widget) => widget is SkeletonBox && widget.width == AppSizes.avatarList,
  );
  const users = [
    User(id: 1, login: 'mojombo', avatarUrl: 'https://example.com/1'),
    User(id: 2, login: 'defunkt', avatarUrl: 'https://example.com/2'),
  ];

  late _MockUserRepository repository;

  setUp(() {
    repository = _MockUserRepository();
  });

  List<Override> overrides() {
    return [
      userRepositoryProvider.overrideWithValue(repository),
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
      const UserListScreen(),
      overrides: overrides(),
      themeMode: themeMode,
    );
  }

  testWidgets('shows a loading skeleton first', (tester) async {
    final pending = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) => pending.future);

    await pumpScreen(tester);

    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    expect(find.byType(UserListTile), findsNothing);
  });

  testWidgets('shows users', (tester) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.userListTitle), findsOneWidget);
    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text('defunkt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('draws over the backdrop with a header instead of an app bar', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));

    await tester.pumpApp(
      const UserListScreen(),
      overrides: [
        ...overrides(),
        clockProvider.overrideWithValue(() => DateTime(2026, 11, 30, 21)),
      ],
    );
    await tester.pump();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(PageBackdrop), findsOneWidget);
    expect(find.text(l10n.userListGreetingEvening), findsOneWidget);
    expect(find.text(l10n.userListAllUsers), findsOneWidget);
    expect(find.byType(UserListTile), findsNWidgets(2));
  });

  testWidgets('keeps the header above the empty and error states', (
    tester,
  ) async {
    when(
      () => repository.getUsers(since: any(named: 'since')),
    ).thenAnswer((_) async => const UserPage(users: <User>[], nextSince: null));
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(UserListHeader), findsOneWidget);
    expect(find.text(l10n.userListEmpty), findsOneWidget);
    expect(find.text(l10n.userListAllUsers), findsNothing);

    when(() => repository.getUsers(since: any(named: 'since')))
        .thenThrow(const NetworkFailure());
    await tester.pumpWidget(const SizedBox.shrink());
    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(UserListHeader), findsOneWidget);
    expect(find.text(l10n.userListLoadError), findsOneWidget);
  });

  testWidgets('the last row clears the home indicator', (tester) async {
    final manyUsers = [
      for (var id = 1; id <= 20; id++)
        User(id: id, login: 'user$id', avatarUrl: 'https://example.com/$id'),
    ];
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => UserPage(users: manyUsers, nextSince: null));
    tester.view
      ..physicalSize = const Size(402, 874)
      ..devicePixelRatio = 1
      ..padding = const FakeViewPadding(top: 62, bottom: 34);
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();

    expect(tester.widget<SafeArea>(find.byType(SafeArea)).bottom, isFalse);
    final scrollable = find.byType(Scrollable);
    await tester.drag(scrollable, const Offset(0, -4000));
    await tester.pump();
    final position = tester.state<ScrollableState>(scrollable).position;
    expect(position.pixels, greaterThan(0));
    expect(position.pixels, position.maxScrollExtent);
    final lastRow = tester.getRect(
      find.ancestor(
        of: find.text('user20'),
        matching: find.byType(UserListTile),
      ),
    );
    expect(lastRow.bottom, lessThanOrEqualTo(874 - 34));
  });

  testWidgets('the error state fits a small phone at 200% text', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenThrow(const NetworkFailure());
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    for (final size in const [Size(360, 640), Size(915, 412)]) {
      await pumpScreen(tester, size: size);
      await tester.pump();

      expect(find.text(l10n.commonTryAgain), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('loaded users fit every size and theme at 200% text', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));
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

        expect(find.text('mojombo'), findsOneWidget);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('shows the empty state', (tester) async {
    when(
      () => repository.getUsers(since: any(named: 'since')),
    ).thenAnswer((_) async => const UserPage(users: <User>[], nextSince: null));

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.userListEmpty), findsOneWidget);
  });

  testWidgets('retries after an error', (tester) async {
    var attempt = 0;
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async {
          attempt += 1;
          if (attempt == 1) {
            throw const NetworkFailure();
          }
          return const UserPage(users: users, nextSince: null);
        });

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.userListLoadError), findsOneWidget);
    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();
    await tester.pump();

    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text(l10n.userListLoadError), findsNothing);
  });

  testWidgets('counts down a rate limit and retries after the reset', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 6, 15, 12);
    var attempt = 0;
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async {
          attempt += 1;
          if (attempt == 1) {
            throw RateLimitedFailure(now.add(const Duration(minutes: 2)));
          }
          return const UserPage(users: users, nextSince: null);
        });

    await tester.pumpApp(
      const UserListScreen(),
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

    expect(find.text('mojombo'), findsOneWidget);
    expect(find.byType(RateLimitRecovery), findsNothing);
  });

  testWidgets('keeps the header while loading and when rate limited', (
    tester,
  ) async {
    final pending = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) => pending.future);
    await pumpScreen(tester);

    expect(find.byType(UserListHeader), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);

    final now = DateTime.utc(2026, 6, 15, 12);
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async {
          throw RateLimitedFailure(now.add(const Duration(minutes: 5)));
        });
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pumpApp(
      const UserListScreen(),
      overrides: [...overrides(), clockProvider.overrideWithValue(() => now)],
    );
    await tester.pump();

    expect(find.byType(UserListHeader), findsOneWidget);
    expect(find.byType(RateLimitRecovery), findsOneWidget);
    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets('cancels the rate-limit timer when the screen is disposed', (
    tester,
  ) async {
    final now = DateTime.utc(2026, 6, 15, 12);
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async {
          throw RateLimitedFailure(now.add(const Duration(minutes: 5)));
        });

    await tester.pumpApp(
      const UserListScreen(),
      overrides: [...overrides(), clockProvider.overrideWithValue(() => now)],
    );
    await tester.pump();
    expect(find.byType(RateLimitRecovery), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(minutes: 5));

    expect(tester.takeException(), isNull);
  });

  testWidgets('does not start a timer when the list is not rate limited', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));

    await pumpScreen(tester);
    await tester.pump();

    expect(find.byType(RateLimitRecovery), findsNothing);
    await tester.pump(const Duration(minutes: 3));

    verify(() => repository.getUsers(since: any(named: 'since'))).called(1);
    expect(find.text('mojombo'), findsOneWidget);
  });

  testWidgets('uses one column on phones and two on wide windows', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));
    const sizes = <(Size, int)>[
      (Size(360, 640), 1),
      (Size(412, 915), 1),
      (Size(915, 412), 2),
      (Size(1280, 800), 2),
    ];

    for (final (size, columns) in sizes) {
      await pumpScreen(tester, size: size);
      await tester.pump();

      expect(find.text('mojombo'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byKey(const ValueKey('user-row-0')),
          matching: find.byType(UserListTile),
        ),
        findsNWidgets(columns),
      );
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('light, dark, and 200% text do not overflow', (tester) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));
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

  testWidgets('resizing and theme changes do not fetch again', (tester) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.light;

    await pumpScreen(tester, themeMode: ThemeMode.system);
    await tester.pump();

    tester.view.physicalSize = const Size(1280, 800);
    await tester.pump();
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    await tester.pump(const Duration(milliseconds: 300));

    verify(() => repository.getUsers(since: any(named: 'since'))).called(1);
  });

  testWidgets('loads another page when the list is shorter than the screen', (
    tester,
  ) async {
    when(() => repository.getUsers(since: any(named: 'since'))).thenAnswer((
      invocation,
    ) async {
      final since = invocation.namedArguments[#since] as int?;
      if (since == null) {
        return const UserPage(users: users, nextSince: 2);
      }
      return const UserPage(
        users: [
          User(id: 46, login: 'next-user', avatarUrl: 'https://example.com/46'),
        ],
        nextSince: null,
      );
    });

    await pumpScreen(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text('next-user'), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('does not load more while the end is more than a screen away', (
    tester,
  ) async {
    final many = [
      for (var index = 0; index < 40; index++)
        User(
          id: index,
          login: 'user-$index',
          avatarUrl: 'https://example.com/$index',
        ),
    ];
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => UserPage(users: many, nextSince: 40));
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('user-0'), findsOneWidget);
    expect(find.text('next-user'), findsNothing);
    verify(() => repository.getUsers(since: any(named: 'since'))).called(1);
  });

  testWidgets('loads more when the scroll is within a screen of the end', (
    tester,
  ) async {
    final many = [
      for (var index = 0; index < 40; index++)
        User(
          id: index,
          login: 'user-$index',
          avatarUrl: 'https://example.com/$index',
        ),
    ];
    when(() => repository.getUsers(since: any(named: 'since'))).thenAnswer((
      invocation,
    ) async {
      final since = invocation.namedArguments[#since] as int?;
      if (since == null) {
        return UserPage(users: many, nextSince: 40);
      }
      return const UserPage(
        users: [
          User(id: 46, login: 'next-user', avatarUrl: 'https://example.com/46'),
        ],
        nextSince: null,
      );
    });
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();
    verify(() => repository.getUsers(since: any(named: 'since'))).called(1);

    await tester.scrollUntilVisible(find.text('user-39'), 500);
    await tester.pump();
    await tester.pump();

    expect(find.text('next-user'), findsOneWidget);
    verify(() => repository.getUsers(since: 40)).called(1);
  });

  testWidgets('stops when there is no next page', (tester) async {
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) async => const UserPage(users: users, nextSince: null));

    await pumpScreen(tester);
    await tester.pump();
    await tester.pump();

    verify(() => repository.getUsers(since: any(named: 'since'))).called(1);
    expect(find.byType(CircularProgressIndicator), findsNothing);
  });

  testWidgets('keeps loaded users and retries a failed next page', (
    tester,
  ) async {
    var nextAttempt = 0;
    when(() => repository.getUsers(since: any(named: 'since'))).thenAnswer((
      invocation,
    ) async {
      final since = invocation.namedArguments[#since] as int?;
      if (since == null) {
        return const UserPage(users: users, nextSince: 2);
      }
      nextAttempt += 1;
      if (nextAttempt == 1) {
        throw const NetworkFailure();
      }
      return const UserPage(
        users: [
          User(id: 46, login: 'next-user', avatarUrl: 'https://example.com/46'),
        ],
        nextSince: null,
      );
    });

    await pumpScreen(tester);
    await tester.pump();
    await tester.pump();

    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text(l10n.userListLoadError), findsOneWidget);
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement(l10n.userListLoadError),
    ]);
    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();
    await tester.pump();

    expect(find.text('next-user'), findsOneWidget);
    expect(find.text(l10n.userListLoadError), findsNothing);
  });

  testWidgets('recovers from a later-page rate limit when it resets', (
    tester,
  ) async {
    var now = DateTime.utc(2026, 6, 15, 12);
    var laterAttempts = 0;
    when(() => repository.getUsers(since: any(named: 'since'))).thenAnswer((
      invocation,
    ) async {
      final since = invocation.namedArguments[#since] as int?;
      if (since == null) {
        return const UserPage(users: users, nextSince: 2);
      }
      laterAttempts += 1;
      if (laterAttempts == 1) {
        throw RateLimitedFailure(now.add(const Duration(minutes: 2)));
      }
      return const UserPage(
        users: [
          User(id: 46, login: 'next-user', avatarUrl: 'https://example.com/46'),
        ],
        nextSince: null,
      );
    });

    await tester.pumpApp(
      const UserListScreen(),
      overrides: [...overrides(), clockProvider.overrideWithValue(() => now)],
    );
    await tester.pump();
    await tester.pump();

    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text(l10n.stateRateLimitMessage(2)), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(
      tester.takeAnnouncements().last,
      isAccessibilityAnnouncement(l10n.stateRateLimitMessage(2)),
    );

    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(l10n.stateRateLimitMessage(1)), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
    expect(tester.takeAnnouncements(), isEmpty);

    now = now.add(const Duration(minutes: 1));
    await tester.pump(const Duration(minutes: 1));
    expect(find.text(l10n.stateRateLimitReady), findsOneWidget);
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement(l10n.stateRateLimitReady),
    ]);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNotNull,
    );

    await tester.tap(find.text(l10n.commonTryAgain));
    await tester.pump();
    await tester.pump();

    expect(find.text('next-user'), findsOneWidget);
    expect(find.byType(RateLimitRecovery), findsNothing);
  });

  testWidgets('does not request the next page twice', (tester) async {
    final second = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((invocation) async {
          final since = invocation.namedArguments[#since] as int?;
          if (since == null) {
            return const UserPage(users: users, nextSince: 2);
          }
          return await second.future;
        });

    await pumpScreen(tester);
    await tester.pump();
    await tester.pump();
    await tester.pump();

    verify(() => repository.getUsers(since: 2)).called(1);
    second.complete(
      const UserPage(
        users: [
          User(id: 46, login: 'next-user', avatarUrl: 'https://example.com/46'),
        ],
        nextSince: null,
      ),
    );
    await tester.pump();

    expect(find.text('next-user'), findsOneWidget);
  });

  testWidgets(
    'keeps later users and the scroll offset when the window changes',
    (tester) async {
      final many = [
        for (var index = 0; index < 30; index++)
          User(
            id: index,
            login: 'user-$index',
            avatarUrl: 'https://example.com/$index',
          ),
      ];
      when(() => repository.getUsers(since: any(named: 'since')))
          .thenAnswer((invocation) async {
            final since = invocation.namedArguments[#since] as int?;
            if (since == null) {
              return UserPage(users: many, nextSince: 29);
            }
            return const UserPage(
              users: [
                User(
                  id: 46,
                  login: 'next-user',
                  avatarUrl: 'https://example.com/46',
                ),
              ],
              nextSince: null,
            );
          });
      tester.view
        ..physicalSize = const Size(360, 640)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      await pumpScreen(tester);
      await tester.pump();
      await tester.scrollUntilVisible(find.text('user-29'), 300);
      await tester.pump();
      await tester.pump();
      expect(find.text('next-user'), findsOneWidget);
      await tester.drag(
        find.byKey(const PageStorageKey<String>('user-list')),
        const Offset(0, -200),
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
      await tester.scrollUntilVisible(find.text('next-user'), 300);
      expect(find.text('next-user'), findsOneWidget);
      verify(() => repository.getUsers(since: any(named: 'since'))).called(2);
    },
  );

  testWidgets('the loading skeleton fits every size in both themes', (
    tester,
  ) async {
    final pending = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) => pending.future);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    const sizes = [
      Size(360, 640),
      Size(412, 915),
      Size(915, 412),
      Size(1280, 800),
    ];

    for (final themeMode in [ThemeMode.light, ThemeMode.dark]) {
      for (final size in sizes) {
        await pumpScreen(tester, themeMode: themeMode, size: size);
        final columns = size.width >= 840 ? 2 : 1;
        expect(avatarBones, findsNWidgets(6 * columns));
        expect(find.byType(Shimmer), findsOneWidget);
        expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
        final context = tester.element(avatarBones.first);
        final expected = Theme.of(context).colorScheme.surfaceContainerHigh;
        final decoration =
            tester
                    .widget<DecoratedBox>(
                      find
                          .descendant(
                            of: avatarBones.first,
                            matching: find.byType(DecoratedBox),
                          )
                          .first,
                    )
                    .decoration
                as BoxDecoration;
        expect(decoration.color, expected);
        expect(tester.takeException(), isNull);
      }
    }
  });

  testWidgets('the loading skeleton is still when motion is reduced', (
    tester,
  ) async {
    final pending = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((_) => pending.future);

    await tester.pumpWidget(
      ProviderScope(
        overrides: overrides(),
        child: MaterialApp(
          darkTheme: AppTheme.dark(),
          home: Builder(
            builder: (context) {
              return MediaQuery(
                data: MediaQuery.of(context).copyWith(disableAnimations: true),
                child: const UserListScreen(),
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
    expect(avatarBones, findsNWidgets(6));
    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows one skeleton row while loading another page', (
    tester,
  ) async {
    final more = Completer<UserPage>();
    when(() => repository.getUsers(since: any(named: 'since')))
        .thenAnswer((invocation) {
          final since = invocation.namedArguments[#since] as int?;
          if (since == null) {
            return Future.value(const UserPage(users: users, nextSince: 2));
          }
          return more.future;
        });

    await pumpScreen(tester, size: const Size(360, 640));
    await tester.pump();
    await tester.pump();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(avatarBones, findsOneWidget);
    expect(find.byType(Shimmer), findsOneWidget);
    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    expect(tester.takeAnnouncements(), [
      isAccessibilityAnnouncement(l10n.commonLoading),
    ]);

    await pumpScreen(tester, size: const Size(1280, 800));
    await tester.pump();
    await tester.pump();

    expect(avatarBones, findsNWidgets(2));
    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('accessibility', () {
    void stubPages({
      required Future<UserPage> Function() first,
      Future<UserPage> Function()? next,
    }) {
      when(() => repository.getUsers(since: any(named: 'since')))
          .thenAnswer((invocation) {
            final since = invocation.namedArguments[#since] as int?;
            return since == null || next == null ? first() : next();
          });
    }

    Future<void> pumpState(WidgetTester tester, ThemeMode themeMode) async {
      await pumpScreen(tester, themeMode: themeMode);
      await tester.pump();
      await tester.pump();
    }

    /// The next page starts loading near the end of the list, which large
    /// text pushes off screen, so these states scroll there first.
    Future<void> pumpNextPageState(
      WidgetTester tester,
      ThemeMode themeMode,
    ) async {
      await pumpState(tester, themeMode);
      await tester.drag(find.byType(CustomScrollView), const Offset(0, -2000));
      await tester.pump();
      await tester.pump();
    }

    RateLimitedFailure rateLimited() {
      return RateLimitedFailure(DateTime.now().add(const Duration(minutes: 5)));
    }

    testAccessibilityGuidelines('loading', (tester, themeMode) async {
      stubPages(first: () => Completer<UserPage>().future);
      await pumpState(tester, themeMode);
      expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    });

    testAccessibilityGuidelines('loaded', (tester, themeMode) async {
      stubPages(
        first: () async => const UserPage(users: users, nextSince: null),
      );
      await pumpState(tester, themeMode);
      expect(find.byType(UserListTile), findsWidgets);
    });

    testAccessibilityGuidelines('loading more', (tester, themeMode) async {
      stubPages(
        first: () async => const UserPage(users: users, nextSince: 2),
        next: () => Completer<UserPage>().future,
      );
      await pumpNextPageState(tester, themeMode);
      expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    });

    testAccessibilityGuidelines('next page error', (tester, themeMode) async {
      stubPages(
        first: () async => const UserPage(users: users, nextSince: 2),
        next: () => Future.error(const NetworkFailure()),
      );
      await pumpNextPageState(tester, themeMode);
      expect(find.text(l10n.userListLoadError), findsOneWidget);
    });

    testAccessibilityGuidelines('next page rate limit', (
      tester,
      themeMode,
    ) async {
      stubPages(
        first: () async => const UserPage(users: users, nextSince: 2),
        next: () => Future.error(rateLimited()),
      );
      await pumpNextPageState(tester, themeMode);
      expect(find.text(l10n.stateRateLimitMessage(5)), findsOneWidget);
    });

    testAccessibilityGuidelines('error', (tester, themeMode) async {
      stubPages(first: () => Future.error(const NetworkFailure()));
      await pumpState(tester, themeMode);
      expect(find.text(l10n.userListLoadError), findsOneWidget);
    });

    testAccessibilityGuidelines('empty', (tester, themeMode) async {
      stubPages(first: () async => const UserPage(users: [], nextSince: null));
      await pumpState(tester, themeMode);
      expect(find.text(l10n.userListEmpty), findsOneWidget);
    });

    testAccessibilityGuidelines('rate limit', (tester, themeMode) async {
      stubPages(first: () => Future.error(rateLimited()));
      await pumpState(tester, themeMode);
      expect(find.text(l10n.stateRateLimitMessage(5)), findsOneWidget);
    });
  });
}
