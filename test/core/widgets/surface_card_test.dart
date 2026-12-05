import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_colors.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_shadows.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/surface_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/focus_ring.dart';
import '../../helpers/pump_app.dart';

void main() {
  for (final (name, mode, theme) in [
    ('day', ThemeMode.light, AppTheme.light()),
    ('night', ThemeMode.dark, AppTheme.dark()),
  ]) {
    testWidgets('$name card uses the theme surface, radius and shadow', (
      tester,
    ) async {
      await tester.pumpApp(
        const Scaffold(body: SurfaceCard(child: Text('content'))),
        themeMode: mode,
      );

      final material = tester.widget<Material>(
        find.descendant(
          of: find.byType(SurfaceCard),
          matching: find.byType(Material),
        ),
      );
      expect(material.color, theme.colorScheme.surfaceContainerLow);
      expect(material.borderRadius, BorderRadius.circular(AppRadius.lg));
      expect(material.clipBehavior, Clip.antiAlias);

      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find
                        .descendant(
                          of: find.byType(SurfaceCard),
                          matching: find.byType(DecoratedBox),
                        )
                        .first,
                  )
                  .decoration
              as BoxDecoration;
      expect(
        decoration.boxShadow,
        AppShadows.card(theme.extension<AppColors>()!.cardShadow),
      );
      expect(find.text('content'), findsOneWidget);
    });
  }

  testWidgets('is not tappable without onTap', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: SurfaceCard(child: Text('content'))),
    );

    expect(
      find.descendant(
        of: find.byType(SurfaceCard),
        matching: find.byType(InkWell),
      ),
      findsNothing,
    );
  });

  testWidgets('calls onTap and applies radius and padding', (tester) async {
    var taps = 0;
    await tester.pumpApp(
      Scaffold(
        body: SurfaceCard(
          onTap: () => taps++,
          radius: AppRadius.md,
          padding: const EdgeInsets.all(8),
          child: const Text('content'),
        ),
      ),
    );

    await tester.tap(find.text('content'));
    expect(taps, 1);
    final material = tester.widget<Material>(
      find.descendant(
        of: find.byType(SurfaceCard),
        matching: find.byType(Material),
      ),
    );
    expect(material.borderRadius, BorderRadius.circular(AppRadius.md));
    expect(
      tester.widget<Padding>(
        find.ancestor(of: find.text('content'), matching: find.byType(Padding)),
      ),
      isA<Padding>().having(
        (padding) => padding.padding,
        'padding',
        const EdgeInsets.all(8),
      ),
    );
  });

  for (final (name, mode) in [
    ('day', ThemeMode.light),
    ('night', ThemeMode.dark),
  ]) {
    testWidgets('$name fits portrait and landscape at 200% text', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      addTearDown(tester.view.reset);

      for (final size in const [Size(360, 640), Size(915, 412)]) {
        tester.view
          ..physicalSize = size
          ..devicePixelRatio = 1;
        await tester.pumpApp(
          Scaffold(
            body: Center(
              child: Semantics(
                button: true,
                label: 'content',
                child: SurfaceCard(
                  onTap: () {},
                  padding: const EdgeInsets.all(16),
                  child: const Text('content'),
                ),
              ),
            ),
          ),
          themeMode: mode,
        );

        expect(tester.takeException(), isNull);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }
    });
  }

  testWidgets('a tappable card shows the focus ring on Tab', (tester) async {
    await tester.pumpApp(
      Scaffold(
        body: SurfaceCard(onTap: () {}, child: const Text('content')),
      ),
    );
    expect(isFocusRingVisible(tester, find.byType(SurfaceCard)), isFalse);

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();

    expect(isFocusRingVisible(tester, find.byType(SurfaceCard)), isTrue);
  });
}
