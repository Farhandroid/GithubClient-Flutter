import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_sizes.dart';

void main() {
  test('size tokens match the design system', () {
    expect(AppSizes.tapTarget, 48);
    expect(AppSizes.icon, 24);
    expect(AppSizes.iconSmall, 16);
    expect(AppSizes.avatarList, 40);
    expect(AppSizes.avatarProfile, 96);
    expect(AppSizes.contentMaxWidth, 840);
  });
}
