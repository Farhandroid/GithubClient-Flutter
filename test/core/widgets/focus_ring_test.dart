import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/core/widgets/focus_ring.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  final radius = BorderRadius.circular(12);

  Future<void> pumpRing(WidgetTester tester, {ThemeMode? themeMode}) {
    return tester.pumpApp(
      Material(
        child: Center(
          child: FocusRing(
            borderRadius: radius,
            child: InkWell(
              onTap: () {},
              child: const SizedBox.square(dimension: 48),
            ),
          ),
        ),
      ),
      themeMode: themeMode ?? ThemeMode.light,
    );
  }

  BoxDecoration ringDecoration(WidgetTester tester) {
    final box = tester.widget<DecoratedBox>(
      find
          .descendant(
            of: find.byType(FocusRing),
            matching: find.byType(DecoratedBox),
          )
          .first,
    );
    expect(box.position, DecorationPosition.foreground);
    return box.decoration as BoxDecoration;
  }

  void useHighlightStrategy(FocusHighlightStrategy strategy) {
    FocusManager.instance.highlightStrategy = strategy;
    addTearDown(
      () => FocusManager.instance.highlightStrategy =
          FocusHighlightStrategy.automatic,
    );
  }

  testWidgets('draws nothing without focus', (tester) async {
    await pumpRing(tester);

    expect(ringDecoration(tester).border, isNull);
  });

  for (final (themeMode, scheme) in [
    (ThemeMode.light, lightColorScheme),
    (ThemeMode.dark, darkColorScheme),
  ]) {
    testWidgets('${themeMode.name}: Tab focus draws a 2 dp primary ring', (
      tester,
    ) async {
      await pumpRing(tester, themeMode: themeMode);

      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();

      final decoration = ringDecoration(tester);
      expect(
        decoration.border,
        Border.all(color: scheme.primary, width: AppSizes.focusRing),
      );
      expect(decoration.borderRadius, radius);
    });
  }

  testWidgets('removes the ring when focus leaves', (tester) async {
    useHighlightStrategy(FocusHighlightStrategy.alwaysTraditional);
    await pumpRing(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ringDecoration(tester).border, isNotNull);

    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pump();

    expect(ringDecoration(tester).border, isNull);
  });

  testWidgets('shows no ring for focus in touch mode', (tester) async {
    useHighlightStrategy(FocusHighlightStrategy.alwaysTouch);
    await pumpRing(tester);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(FocusManager.instance.primaryFocus?.context?.widget, isA<Focus>());
    expect(ringDecoration(tester).border, isNull);
  });

  testWidgets('follows a change to keyboard mode while focused', (
    tester,
  ) async {
    useHighlightStrategy(FocusHighlightStrategy.alwaysTouch);
    await pumpRing(tester);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(ringDecoration(tester).border, isNull);

    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTraditional;
    await tester.pump();

    expect(ringDecoration(tester).border, isNotNull);
  });
}
