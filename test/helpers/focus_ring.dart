import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/widgets/focus_ring.dart';
import 'package:material_ui/material_ui.dart';

/// Whether the [FocusRing] inside [widget] draws its ring.
bool isFocusRingVisible(WidgetTester tester, Finder widget) {
  final ring = find.descendant(of: widget, matching: find.byType(FocusRing));
  final box = tester.widget<DecoratedBox>(
    find.descendant(of: ring, matching: find.byType(DecoratedBox)).first,
  );
  return (box.decoration as BoxDecoration).border != null;
}
