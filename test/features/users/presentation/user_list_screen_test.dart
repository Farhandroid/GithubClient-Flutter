import 'dart:async';

import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/core/network/api_failure.dart';
import 'package:github_client_flutter/features/users/data/user_repository_provider.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/domain/user_repository.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_screen.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';

import '../../../helpers/offline_cache_manager.dart';
import '../../../helpers/pump_app.dart';

class _MockUserRepository extends Mock implements UserRepository;

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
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
    final pending = Completer<List<User>>();
    when(repository.getUsers).thenAnswer((_) => pending.future);

    await pumpScreen(tester);

    expect(find.bySemanticsLabel(l10n.commonLoading), findsOneWidget);
    expect(find.byType(UserListTile), findsNothing);
  });

  testWidgets('shows users', (tester) async {
    when(repository.getUsers).thenAnswer((_) async => users);

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.userListTitle), findsOneWidget);
    expect(find.text('mojombo'), findsOneWidget);
    expect(find.text('defunkt'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows the empty state', (tester) async {
    when(repository.getUsers).thenAnswer((_) async => const <User>[]);

    await pumpScreen(tester);
    await tester.pump();

    expect(find.text(l10n.userListEmpty), findsOneWidget);
  });

  testWidgets('retries after an error', (tester) async {
    var attempt = 0;
    when(repository.getUsers).thenAnswer((_) async {
      attempt += 1;
      if (attempt == 1) {
        throw const NetworkFailure();
      }
      return users;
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

  testWidgets('shows a rate limit and disables retry', (tester) async {
    when(repository.getUsers).thenAnswer((_) async {
      throw RateLimitedFailure(DateTime.utc(2026, 6, 15, 13));
    });

    await tester.pumpApp(
      const UserListScreen(),
      overrides: [
        ...overrides(),
        clockProvider.overrideWithValue(DateTime.utc(2026, 6, 15, 12)),
      ],
    );
    await tester.pump();

    expect(find.text(l10n.stateRateLimitMessage(60)), findsOneWidget);
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).onPressed,
      isNull,
    );
  });

  testWidgets('uses one column on phones and two on wide windows', (
    tester,
  ) async {
    when(repository.getUsers).thenAnswer((_) async => users);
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
    when(repository.getUsers).thenAnswer((_) async => users);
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
    when(repository.getUsers).thenAnswer((_) async => users);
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

    verify(repository.getUsers).called(1);
  });

  testWidgets('meets tap target and contrast guidelines', (tester) async {
    when(repository.getUsers).thenAnswer((_) async => users);
    tester.view
      ..physicalSize = const Size(360, 640)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await pumpScreen(tester);
    await tester.pump();

    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
  });
}
