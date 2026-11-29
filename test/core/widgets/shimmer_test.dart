import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/core/widgets/shimmer.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('the sweep runs and is disposed with the widget', (tester) async {
    await tester.pumpApp(
      const Shimmer(
        child: Column(
          children: [
            SkeletonBox(width: 80, height: 12),
            SkeletonBox(width: 48, height: 8),
            SkeletonCircle(size: 40),
          ],
        ),
      ),
    );

    expect(tester.binding.transientCallbackCount, 1);
    expect(find.byType(ShaderMask), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(Shimmer),
        matching: find.byType(RepaintBoundary),
      ),
      findsOneWidget,
    );

    await tester.pump(const Duration(milliseconds: 1600));

    expect(tester.binding.transientCallbackCount, 1);
    expect(tester.takeException(), isNull);

    await tester.pumpWidget(const SizedBox.shrink());

    expect(tester.binding.transientCallbackCount, 0);
  });

  testWidgets('stays still when animations are disabled', (tester) async {
    await tester.pumpApp(
      Builder(
        builder: (context) {
          return MediaQuery(
            data: MediaQuery.of(context).copyWith(disableAnimations: true),
            child: const Shimmer(child: SkeletonBox(width: 80, height: 12)),
          );
        },
      ),
    );

    expect(tester.binding.transientCallbackCount, 0);
    expect(find.byType(ShaderMask), findsNothing);
    expect(find.byType(SkeletonBox), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));

    expect(tester.binding.transientCallbackCount, 0);
    expect(tester.takeException(), isNull);
  });

  testWidgets('bones use the theme color in light and dark', (tester) async {
    for (final themeMode in ThemeMode.values) {
      if (themeMode == ThemeMode.system) {
        continue;
      }
      await tester.pumpApp(
        const SkeletonBox(width: 80, height: 12),
        themeMode: themeMode,
      );

      final context = tester.element(find.byType(SkeletonBox));
      final expected = Theme.of(context).colorScheme.surfaceContainerHigh;
      final decoration =
          tester
                  .widget<DecoratedBox>(
                    find.descendant(
                      of: find.byType(SkeletonBox),
                      matching: find.byType(DecoratedBox),
                    ),
                  )
                  .decoration
              as BoxDecoration;

      expect(decoration.color, expected);
      expect(decoration.borderRadius, BorderRadius.circular(AppRadius.xs));
    }
  });

  testWidgets('a circle uses the theme color', (tester) async {
    await tester.pumpApp(const SkeletonCircle(size: 40));

    final context = tester.element(find.byType(SkeletonCircle));
    final expected = Theme.of(context).colorScheme.surfaceContainerHigh;
    final decoration =
        tester
                .widget<DecoratedBox>(
                  find.descendant(
                    of: find.byType(SkeletonCircle),
                    matching: find.byType(DecoratedBox),
                  ),
                )
                .decoration
            as BoxDecoration;

    expect(decoration.color, expected);
    expect(decoration.shape, BoxShape.circle);
  });
}
