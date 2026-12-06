import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/theme/app_text_lines.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('text up to 130% keeps names on 1 line and long text on 3', () {
    for (final scale in [1.0, 1.3]) {
      final textScaler = TextScaler.linear(scale);

      expect(AppTextLines.isLargeText(textScaler), isFalse);
      expect(AppTextLines.isStackedLayout(textScaler), isFalse);
      expect(AppTextLines.name(textScaler), 1);
      expect(AppTextLines.nameOverflow(textScaler), TextOverflow.ellipsis);
      expect(AppTextLines.longText(textScaler), 3);
      expect(AppTextLines.longTextOverflow(textScaler), TextOverflow.ellipsis);
    }
  });

  test('text up to 200% lets names take 2 lines and long text any number', () {
    for (final scale in [1.31, 2.0]) {
      final textScaler = TextScaler.linear(scale);

      expect(AppTextLines.isLargeText(textScaler), isTrue);
      expect(AppTextLines.isStackedLayout(textScaler), isFalse);
      expect(AppTextLines.name(textScaler), 2);
      expect(AppTextLines.nameOverflow(textScaler), TextOverflow.ellipsis);
      expect(AppTextLines.longText(textScaler), isNull);
      expect(AppTextLines.longTextOverflow(textScaler), isNull);
    }
  });

  test('text above 200% stacks rows and never cuts names', () {
    for (final scale in [2.01, 3.1]) {
      final textScaler = TextScaler.linear(scale);

      expect(AppTextLines.isLargeText(textScaler), isTrue);
      expect(AppTextLines.isStackedLayout(textScaler), isTrue);
      expect(AppTextLines.name(textScaler), isNull);
      expect(AppTextLines.nameOverflow(textScaler), isNull);
      expect(AppTextLines.longText(textScaler), isNull);
      expect(AppTextLines.longTextOverflow(textScaler), isNull);
    }
  });

  test('reads a non-linear scale at the body text size', () {
    const textScaler = _SmallTextFirstScaler();

    expect(textScaler.scale(10) / 10, greaterThan(AppTextLines.largeTextScale));
    expect(AppTextLines.isLargeText(textScaler), isFalse);
    expect(AppTextLines.isStackedLayout(textScaler), isFalse);
  });
}

/// Like Android 14+: small text grows more than body text.
final class _SmallTextFirstScaler extends TextScaler {
  const new();

  @override
  double scale(double fontSize) => fontSize < 12 ? fontSize * 2 : fontSize;

  @override
  double get textScaleFactor => 1;

  @override
  TextScaler clamp({double minScaleFactor = 0, double maxScaleFactor = 1}) {
    return this;
  }
}
