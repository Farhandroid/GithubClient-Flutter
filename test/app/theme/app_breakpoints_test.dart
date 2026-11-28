import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_breakpoints.dart';

void main() {
  test('window size class boundaries match the design system', () {
    expect(WindowSizeClass.fromWidth(599), WindowSizeClass.compact);
    expect(WindowSizeClass.fromWidth(600), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(839), WindowSizeClass.medium);
    expect(WindowSizeClass.fromWidth(840), WindowSizeClass.expanded);
  });
}
