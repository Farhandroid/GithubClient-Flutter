import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/app.dart';
import 'package:github_client_flutter/features/users/presentation/user_list_screen.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/accessibility_guidelines.dart';
import '../helpers/pending_user_repository.dart';
import '../helpers/pump_app.dart';

void main() {
  testWidgets('pumpApp shows the user list screen', (tester) async {
    await tester.pumpApp(
      const UserListScreen(),
      overrides: [pendingUsersOverride],
    );

    expect(find.byType(UserListScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('exposes English localizations', (tester) async {
    await tester.pumpWidget(_app());

    final context = tester.element(find.byType(UserListScreen));

    expect(AppLocalizations.of(context), isA<AppLocalizations>());
    expect(Localizations.localeOf(context), const Locale('en'));
  });

  testWidgets('shows the user list at the initial route', (tester) async {
    await tester.pumpWidget(_app());

    expect(find.byType(UserListScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('stays on the user list in light and dark themes', (
    tester,
  ) async {
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    for (final brightness in Brightness.values) {
      tester.platformDispatcher.platformBrightnessTestValue = brightness;
      await tester.pumpWidget(_app());

      expect(find.byType(UserListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('stays on the user list when the window size changes', (
    tester,
  ) async {
    const sizes = <Size>[
      Size(360, 640),
      Size(412, 915),
      Size(915, 412),
      Size(1280, 800),
    ];

    await tester.pumpWidget(_app());

    for (var index = 0; index < sizes.length; index++) {
      final size = sizes[index];
      tester.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      if (index == 0) {
        addTearDown(tester.view.reset);
      }
      await tester.pump();

      expect(find.byType(UserListScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    }
  });

  testWidgets('marks its labels as English on a phone set to Japanese', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ja', 'JP')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);

    await tester.pumpWidget(_app());

    expectLabelsMarkedEnglish(tester);
  });

  testWidgets('does not overflow at 200% text scale', (tester) async {
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await tester.pumpWidget(_app());

    expect(find.byType(UserListScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

Widget _app() {
  return ProviderScope(overrides: [pendingUsersOverride], child: const App());
}
