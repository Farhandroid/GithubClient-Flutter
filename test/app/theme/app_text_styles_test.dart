import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_color_schemes.dart';
import 'package:github_client_flutter/app/theme/app_text_styles.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('monoSmall matches the design system', () {
    for (final scheme in [lightColorScheme, darkColorScheme]) {
      final style = AppTextStyles.fromColorScheme(scheme).monoSmall;

      expect(style.fontSize, 13);
      expect(style.height, 18 / 13);
      expect(style.fontWeight, FontWeight.w400);
      expect(style.fontFamily, 'monospace');
      expect(style.fontFamilyFallback, const ['Menlo', 'Courier']);
      expect(style.color, scheme.onSurfaceVariant);
    }
  });
}
