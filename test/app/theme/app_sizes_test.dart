import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';

void main() {
  test('size tokens match the design system', () {
    expect(AppSizes.tapTarget, 48);
    expect(AppSizes.icon, 24);
    expect(AppSizes.iconSmall, 16);
    expect(AppSizes.avatarList, 40);
    expect(AppSizes.avatarProfile, 104);
    expect(AppSizes.avatarRing, 4);
    expect(AppSizes.rowArrow, 32);
    expect(AppSizes.focusRing, 2);
    expect(AppSizes.statRowMinWidth, 288);
    expect(AppSizes.contentMaxWidth, 840);
    expect(AppSizes.backdropHeight, 380);
    expect(AppSizes.glowSize, 240);
  });
}
