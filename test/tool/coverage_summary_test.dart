import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory root;
  late String script;

  setUp(() {
    root = Directory.systemTemp.createTempSync('coverage_summary');
    Directory('${root.path}/lib/l10n').createSync(recursive: true);
    File('${root.path}/lib/kept.dart').writeAsStringSync('void kept() {}\n');
    File('${root.path}/lib/missed.dart')
        .writeAsStringSync('void missed() {}\n');
    File('${root.path}/lib/kept.g.dart')
        .writeAsStringSync('void generated() {}\n');
    File('${root.path}/lib/l10n/app_localizations.dart')
        .writeAsStringSync('void l10n() {}\n');
    script = '${Directory.current.path}/tool/coverage_summary.sh';
  });

  tearDown(() {
    root.deleteSync(recursive: true);
  });

  test('skips generated files and lists files missing from the report', () {
    File('${root.path}/lcov.info').writeAsStringSync('''
SF:${root.path}/lib/kept.dart
DA:1,1
DA:2,0
end_of_record
SF:${root.path}/lib/kept.g.dart
DA:1,1
end_of_record
SF:lib/l10n/app_localizations.dart
DA:1,1
end_of_record
''');

    final result = Process.runSync('bash', [
      script,
      '${root.path}/lcov.info',
    ], workingDirectory: root.path);

    expect(result.exitCode, 0, reason: result.stderr.toString());
    final output = result.stdout.toString();
    expect(output, contains('| lib/kept.dart | 1 | 2 | 50.0% |'));
    expect(output, isNot(contains('kept.g.dart')));
    expect(output, isNot(contains('app_localizations.dart |')));
    expect(output, contains('**Total: 50.0% (1/2 lines)**'));
    expect(output, contains('- lib/missed.dart'));
  });

  test('prints zero when the report has no counted lines', () {
    File('${root.path}/lcov.info').writeAsStringSync('''
SF:lib/kept.g.dart
DA:1,0
end_of_record
''');

    final result = Process.runSync('bash', [
      script,
      '${root.path}/lcov.info',
    ], workingDirectory: root.path);

    expect(result.exitCode, 0, reason: result.stderr.toString());
    expect(result.stdout.toString(), contains('**Total: 0.0% (0/0 lines)**'));
  });
}
