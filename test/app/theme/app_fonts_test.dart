import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_fonts.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('font families match the bundled fonts', () {
    expect(AppFonts.sans, 'Plus Jakarta Sans');
    expect(AppFonts.mono, 'JetBrains Mono');
    expect(AppFonts.monoFallback, ['Menlo', 'Roboto Mono']);
  });

  test('weight drives the variable wght axis', () {
    expect(AppFonts.weight(FontWeight.w600), const [FontVariation.weight(600)]);
    expect(AppFonts.weight(FontWeight.w400), const [FontVariation.weight(400)]);
  });
}
