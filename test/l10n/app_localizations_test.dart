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
      'GitHub is limiting requests for now. You can try again in 1 minute.',
    );
    expect(
      l10n.stateRateLimitMessage(12),
      'GitHub is limiting requests for now. You can try again in 12 minutes.',
    );
  });

  test('repository labels group stars and end with the update line', () {
    final l10n = lookupAppLocalizations(const Locale('en'));
    const updated = 'Updated 4 days ago';

    expect(
      l10n.repoCardSemantics(
        'god',
        'Process monitoring',
        3254,
        'Ruby',
        updated,
      ),
      'god, Process monitoring, 3,254 stars, written in Ruby. '
      'Updated 4 days ago. Opens repository.',
    );
    expect(
      l10n.repoCardSemanticsNameOnly('god', 1, updated),
      'god, 1 star. Updated 4 days ago. Opens repository.',
    );
    expect(
      l10n.repoCardReadOnlySemanticsNameOnly('god', 1000, updated),
      'god, 1,000 stars. Updated 4 days ago.',
    );
  });
}
