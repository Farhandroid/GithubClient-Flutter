import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/app/font_licenses.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('yields the bundled OFL license of each font', () async {
    final entries = await fontLicenses(rootBundle).toList();

    expect(entries.map((entry) => entry.packages.single), [
      'Plus Jakarta Sans',
      'JetBrains Mono',
    ]);
    for (final entry in entries) {
      final text = entry.paragraphs.map((p) => p.text).join(' ');
      expect(text, contains('SIL OPEN FONT LICENSE'));
    }
  });
}
