import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:github_client_flutter/l10n/app_localizations.dart';

void main() {
  test('plural strings render counts', () {
    final l10n = lookupAppLocalizations(const Locale('en'));

    expect(l10n.profileFollowers(1), '1 follower');
    expect(l10n.profileFollowers(1234), '1,234 followers');
    expect(
      l10n.stateRateLimitMessage(1),
      'GitHub limit reached. Try again in 1 minute.',
    );
    expect(
      l10n.stateRateLimitMessage(12),
      'GitHub limit reached. Try again in 12 minutes.',
    );
  });
}
