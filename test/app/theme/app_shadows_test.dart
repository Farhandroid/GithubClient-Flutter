import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_shadows.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('card shadow is one soft shadow in the given color', () {
    const color = Color(0x52000000);

    expect(AppShadows.card(color), const [
      BoxShadow(blurRadius: 24, color: color, offset: Offset(0, 8)),
    ]);
  });
}
