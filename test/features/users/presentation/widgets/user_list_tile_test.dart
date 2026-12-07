import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/row_arrow.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:github_client_flutter/core/widgets/user_avatar.dart';
import 'package:github_client_flutter/features/users/domain/user.dart';
import 'package:github_client_flutter/features/users/presentation/user_avatar_cache_manager.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_tile.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/offline_cache_manager.dart';
import '../../../../helpers/pump_app.dart';
import '../../../../helpers/rendered_text.dart';

void main() {
  const user = User(
    id: 1,
    login: 'mojombo',
    avatarUrl: 'https://avatars.githubusercontent.com/u/1?v=4',
  );
  final l10n = lookupAppLocalizations(const Locale('en'));
  final overrides = [
    userAvatarCacheManagerProvider.overrideWithValue(OfflineCacheManager()),
  ];

  testWidgets('shows the login and the letter fallback', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );

    expect(find.text(user.login), findsOneWidget);
    expect(find.text('M'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('without onTap it is not a button', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(UserListTile)),
      isSemantics(label: user.login, isButton: false, hasTapAction: false),
    );
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('with onTap it is a button and calls back', (tester) async {
    var tapped = false;
    await tester.pumpApp(
      Scaffold(
        body: UserListTile(user: user, onTap: () => tapped = true),
      ),
      overrides: overrides,
    );

    expect(
      tester.getSemantics(find.byType(UserListTile)),
      isSemantics(
        label: l10n.userListTileSemantics(user.login),
        isButton: true,
        hasTapAction: true,
      ),
    );

    await tester.tap(find.byType(UserListTile));
    expect(tapped, isTrue);

    tapped = false;
    tester.semantics.tap(
      find.semantics.byLabel(l10n.userListTileSemantics(user.login)),
    );
    expect(tapped, isTrue);
  });

  testWidgets('shows the arrow only when the row can be tapped', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: UserListTile(user: user)),
      overrides: overrides,
    );
    expect(find.byIcon(Icons.arrow_forward_rounded), findsNothing);

    await tester.pumpApp(
      Scaffold(
        body: UserListTile(user: user, onTap: () {}),
      ),
      overrides: overrides,
    );
    expect(find.byIcon(Icons.arrow_forward_rounded), findsOneWidget);
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name row is a card with a rounded avatar and teal arrow', (
      tester,
    ) async {
      await tester.pumpApp(
        Scaffold(
          body: UserListTile(user: user, onTap: () {}),
        ),
        overrides: overrides,
        themeMode: mode,
      );

      final card = tester.widget<SurfaceCard>(find.byType(SurfaceCard));
      expect(card.radius, AppRadius.md);
      expect(
        tester.widget<UserAvatar>(find.byType(UserAvatar)).radius,
        AppRadius.sm,
      );
      final arrow = tester.widget<Icon>(
        find.byIcon(Icons.arrow_forward_rounded),
      );
      expect(arrow.color, theme.colorScheme.onPrimaryContainer);
      final chip =
          tester
                  .widget<DecoratedBox>(
                    find
                        .ancestor(
                          of: find.byIcon(Icons.arrow_forward_rounded),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(chip.color, theme.colorScheme.primaryContainer);
      expect(
        tester.getSize(find.byType(UserListTile)).height,
        greaterThanOrEqualTo(AppSizes.tapTarget),
      );
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  for (final (textScale, lines) in [(1.0, 1), (2.0, 2)]) {
    final percent = (textScale * 100).round();
    testWidgets('a long login takes $lines line(s) at $percent% text', (
      tester,
    ) async {
      tester.view
        ..physicalSize = const Size(320, 480)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = textScale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      const longUser = User(
        id: 18,
        login: 'wayneeseguin-with-a-very-long-login',
        avatarUrl: 'https://example.com/18',
      );

      await tester.pumpApp(
        Scaffold(
          body: UserListTile(user: longUser, onTap: () {}),
        ),
        overrides: overrides,
      );

      final login = find.text(longUser.login);
      expect(renderedLineCount(tester, login), lines);
      expect(renderedParagraph(tester, login).maxLines, lines);
      expect(renderedParagraph(tester, login).overflow, TextOverflow.ellipsis);
      expect(tester.takeException(), isNull);
    });
  }

  group('above 200% text', () {
    const longUser = User(
      id: 18,
      login: 'wayneeseguin-with-a-very-long-login',
      avatarUrl: 'https://example.com/18',
    );

    Future<void> pumpTile(WidgetTester tester, {VoidCallback? onTap}) async {
      tester.view
        ..physicalSize = const Size(402, 874)
        ..devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      tester.platformDispatcher.textScaleFactorTestValue = 3.1;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpApp(
        Scaffold(
          body: SingleChildScrollView(
            child: UserListTile(user: longUser, onTap: onTap),
          ),
        ),
        overrides: overrides,
      );
    }

    testWidgets('the avatar and arrow sit above a full-width login', (
      tester,
    ) async {
      await pumpTile(tester, onTap: () {});

      final login = find.text(longUser.login);
      final loginBox = tester.getRect(login);
      final avatarBox = tester.getRect(find.byType(UserAvatar));
      final arrowBox = tester.getRect(find.byType(RowArrow));
      expect(loginBox.top, greaterThanOrEqualTo(avatarBox.bottom));
      expect(loginBox.top, greaterThanOrEqualTo(arrowBox.bottom));
      expect(loginBox.left, avatarBox.left);
      expect(loginBox.right, arrowBox.right);
      expect(renderedParagraph(tester, login).maxLines, isNull);
      expect(renderedParagraph(tester, login).didExceedMaxLines, isFalse);
      expect(tester.takeException(), isNull);
    });

    testWidgets('a row that cannot be tapped has no arrow', (tester) async {
      await pumpTile(tester);

      expect(find.byType(RowArrow), findsNothing);
      expect(
        tester.getRect(find.text(longUser.login)).top,
        greaterThanOrEqualTo(tester.getRect(find.byType(UserAvatar)).bottom),
      );
      expect(tester.takeException(), isNull);
    });
  });
}
