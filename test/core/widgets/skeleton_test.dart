import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_radius.dart';
import 'package:github_client_flutter/app/theme/app_theme.dart';
import 'package:github_client_flutter/core/widgets/skeleton.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  BoxDecoration decorationOf(WidgetTester tester, Finder bone) {
    return tester
            .widget<DecoratedBox>(
              find.descendant(of: bone, matching: find.byType(DecoratedBox)),
            )
            .decoration
        as BoxDecoration;
  }

  testWidgets('a box uses the bone color and the small radius by default', (
    tester,
  ) async {
    await tester.pumpApp(
      const Scaffold(body: SkeletonBox(height: 12, width: 40)),
    );

    final decoration = decorationOf(tester, find.byType(SkeletonBox));
    expect(decoration.borderRadius, BorderRadius.circular(AppRadius.xs));
    expect(decoration.color, AppTheme.light().colorScheme.surfaceContainerHigh);
    expect(tester.getSize(find.byType(SkeletonBox)), const Size(40, 12));
  });

  testWidgets('a box takes a custom radius', (tester) async {
    await tester.pumpApp(
      const Scaffold(
        body: SkeletonBox(height: 40, width: 40, radius: AppRadius.sm),
      ),
    );

    expect(
      decorationOf(tester, find.byType(SkeletonBox)).borderRadius,
      BorderRadius.circular(AppRadius.sm),
    );
  });

  testWidgets('a box uses the night bone color', (tester) async {
    await tester.pumpApp(
      const Scaffold(body: SkeletonBox(height: 40, width: 40)),
      themeMode: ThemeMode.dark,
    );

    expect(
      decorationOf(tester, find.byType(SkeletonBox)).color,
      AppTheme.dark().colorScheme.surfaceContainerHigh,
    );
  });
}
