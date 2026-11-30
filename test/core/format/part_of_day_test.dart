import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/format/part_of_day.dart';

void main() {
  DateTime at(int hour, [int minute = 0]) =>
      DateTime(2026, 11, 30, hour, minute);

  test('morning runs from 05:00 to 11:59', () {
    expect(PartOfDay.of(at(5)), PartOfDay.morning);
    expect(PartOfDay.of(at(11, 59)), PartOfDay.morning);
  });

  test('afternoon runs from 12:00 to 17:59', () {
    expect(PartOfDay.of(at(12)), PartOfDay.afternoon);
    expect(PartOfDay.of(at(17, 59)), PartOfDay.afternoon);
  });

  test('evening covers 18:00 to 04:59', () {
    expect(PartOfDay.of(at(18)), PartOfDay.evening);
    expect(PartOfDay.of(at(23, 59)), PartOfDay.evening);
    expect(PartOfDay.of(at(0)), PartOfDay.evening);
    expect(PartOfDay.of(at(4, 59)), PartOfDay.evening);
  });
}
