import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/clock.dart';
import 'package:github_client_flutter/features/users/presentation/widgets/user_list_header.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../helpers/pump_app.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));

  Future<void> pumpHeader(
    WidgetTester tester,
    DateTime now, {
    ThemeMode themeMode = ThemeMode.light,
  }) {
    return tester.pumpApp(
      const Scaffold(body: UserListHeader()),
      overrides: [clockProvider.overrideWithValue(() => now)],
      themeMode: themeMode,
    );
  }

  for (final (hour, greeting) in [
    (9, l10n.userListGreetingMorning),
    (14, l10n.userListGreetingAfternoon),
    (21, l10n.userListGreetingEvening),
  ]) {
    testWidgets('greets for $hour:00', (tester) async {
      await pumpHeader(tester, DateTime(2026, 11, 30, hour));

      expect(find.text(greeting), findsOneWidget);
      expect(find.text(l10n.userListTitle), findsOneWidget);
    });
  }

  testWidgets('reads the clock again when the app resumes', (tester) async {
    var now = DateTime(2026, 11, 30, 11, 50);
    await tester.pumpApp(
      const Scaffold(body: UserListHeader()),
      overrides: [clockProvider.overrideWithValue(() => now)],
    );
    expect(find.text(l10n.userListGreetingMorning), findsOneWidget);

    void moveTo(List<AppLifecycleState> states) {
      states.forEach(tester.binding.handleAppLifecycleStateChanged);
    }

    now = DateTime(2026, 11, 30, 13);
    moveTo(const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]);
    await tester.pump();
    expect(find.text(l10n.userListGreetingMorning), findsOneWidget);

    moveTo(const [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]);
    await tester.pump();
    expect(find.text(l10n.userListGreetingAfternoon), findsOneWidget);
  });

  testWidgets('the title is a heading for screen readers', (tester) async {
    await pumpHeader(tester, DateTime(2026, 11, 30, 9));

    expect(
      tester.getSemantics(find.text(l10n.userListTitle)),
      isSemantics(label: l10n.userListTitle, isHeader: true, namesRoute: true),
    );
  });

  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name uses the title and secondary text colors', (
      tester,
    ) async {
      await pumpHeader(tester, DateTime(2026, 11, 30, 9), themeMode: mode);

      final greeting = tester.widget<Text>(
        find.text(l10n.userListGreetingMorning),
      );
      final title = tester.widget<Text>(find.text(l10n.userListTitle));
      expect(greeting.style?.color, theme.colorScheme.onSurfaceVariant);
      expect(title.style?.color, theme.colorScheme.onSurface);
      expect(title.style?.fontSize, theme.textTheme.headlineMedium?.fontSize);
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    });
  }

  testWidgets('wraps instead of overflowing at 200% text', (tester) async {
    tester.view
      ..physicalSize = const Size(320, 480)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await pumpHeader(tester, DateTime(2026, 11, 30, 14));

    expect(tester.takeException(), isNull);
  });
}
