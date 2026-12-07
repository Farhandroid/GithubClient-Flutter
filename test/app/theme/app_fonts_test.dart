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

  test('bold text steps 400 to 600 and 600 to 700', () {
    expect(AppFonts.boldTextWeight(FontWeight.w400), FontWeight.w600);
    expect(AppFonts.boldTextWeight(FontWeight.w600), FontWeight.w700);
    expect(AppFonts.boldTextWeight(FontWeight.w700), FontWeight.w700);
  });

  test('withBoldText moves the weight and the wght axis together', () {
    const regular = TextStyle(
      fontSize: 15,
      fontVariations: [FontVariation.weight(400)],
      fontWeight: FontWeight.w400,
    );

    final bold = AppFonts.withBoldText(regular);

    expect(bold.fontWeight, FontWeight.w600);
    expect(bold.fontVariations, AppFonts.weight(FontWeight.w600));
    expect(bold.fontSize, 15);
    expect(
      AppFonts.withBoldText(const TextStyle()).fontWeight,
      FontWeight.w600,
    );
  });
}
