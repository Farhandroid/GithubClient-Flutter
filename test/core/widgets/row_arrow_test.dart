import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';
import 'package:github_client_flutter/core/widgets/row_arrow.dart';
import 'package:material_ui/material_ui.dart';

import '../../helpers/pump_app.dart';

void main() {
  for (final (themeMode, scheme) in [
    (ThemeMode.light, lightColorScheme),
    (ThemeMode.dark, darkColorScheme),
  ]) {
    testWidgets('${themeMode.name}: a decorative arrow in a container circle', (
      tester,
    ) async {
      await tester.pumpApp(
        const Center(child: RowArrow()),
        themeMode: themeMode,
      );

      expect(tester.getSize(find.byType(RowArrow)), const Size.square(32));
      final circle = tester.widget<DecoratedBox>(
        find.descendant(
          of: find.byType(RowArrow),
          matching: find.byType(DecoratedBox),
        ),
      );
      expect(
        circle.decoration,
        BoxDecoration(color: scheme.primaryContainer, shape: BoxShape.circle),
      );
      final icon = tester.widget<Icon>(
        find.byIcon(Icons.arrow_forward_rounded),
      );
      expect(icon.color, scheme.onPrimaryContainer);
      expect(icon.size, AppSizes.iconSmall);
      expect(find.semantics.byLabel(RegExp('.')), findsNothing);
    });
  }
}
