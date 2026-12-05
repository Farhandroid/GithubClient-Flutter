import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/soft_icon_button.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/focus_ring.dart';
import '../../helpers/pump_app.dart';

void main() {
  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name button is a 48dp soft card that calls back', (
      tester,
    ) async {
      var taps = 0;
      await tester.pumpApp(
        Scaffold(
          body: Center(
            child: SoftIconButton(
              icon: Icons.refresh_rounded,
              tooltip: 'Reload',
              onPressed: () => taps++,
            ),
          ),
        ),
        themeMode: mode,
      );

      expect(tester.getSize(find.byType(SoftIconButton)), const Size(48, 48));
      expect(
        tester.widget<SurfaceCard>(find.byType(SurfaceCard)).radius,
        AppRadius.md,
      );
      final icon = tester.widget<Icon>(find.byIcon(Icons.refresh_rounded));
      expect(icon.color, theme.colorScheme.onSurface);
      expect(icon.size, AppSizes.icon);
      expect(
        tester.getSemantics(find.byIcon(Icons.refresh_rounded)),
        isSemantics(
          tooltip: 'Reload',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          hasTapAction: true,
        ),
      );

      await tester.tap(find.byType(SoftIconButton));
      expect(taps, 1);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    });
  }

  testWidgets('without onPressed it is disabled and dimmed', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: SoftIconButton(
          icon: Icons.open_in_new_rounded,
          tooltip: 'Open in browser',
          onPressed: null,
        ),
      ),
    );

    expect(find.byType(InkWell), findsNothing);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.open_in_new_rounded)).color,
      AppTheme.light().disabledColor,
    );
    expect(
      tester.getSemantics(find.byIcon(Icons.open_in_new_rounded)),
      isSemantics(
        tooltip: 'Open in browser',
        isButton: true,
        hasEnabledState: true,
        isEnabled: false,
      ),
    );
  });

  testWidgets('shows the focus ring on Tab and activates with Enter', (
    tester,
  ) async {
    var pressed = 0;
    await tester.pumpApp(
      Scaffold(
        body: Center(
          child: SoftIconButton(
            icon: Icons.refresh_rounded,
            tooltip: 'Reload',
            onPressed: () => pressed++,
          ),
        ),
      ),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(isFocusRingVisible(tester, find.byType(SoftIconButton)), isTrue);

    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(pressed, 1);
  });
}
