import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/core/format/relative_time.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final l10n = lookupAppLocalizations(const Locale('en'));
  final now = DateTime(2026, 6, 15, 12);

  test('picks a relative phrase or a date', () {
    expect(
      relativeUpdateLabel(l10n, now.subtract(const Duration(seconds: 20)), now),
      l10n.repoCardUpdatedJustNow,
    );
    expect(
      relativeUpdateLabel(l10n, now.subtract(const Duration(minutes: 5)), now),
      l10n.repoCardUpdatedMinutes(5),
    );
    expect(
      relativeUpdateLabel(l10n, now.subtract(const Duration(hours: 3)), now),
      l10n.repoCardUpdatedHours(3),
    );
    expect(
      relativeUpdateLabel(l10n, now.subtract(const Duration(days: 4)), now),
      l10n.repoCardUpdatedDays(4),
    );
    final older = now.subtract(const Duration(days: 40));
    expect(
      relativeUpdateLabel(l10n, older, now),
      l10n.repoCardUpdatedOn(DateFormat.yMMMd().format(older.toLocal())),
    );
  });
}
