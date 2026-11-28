import 'package:github_client_flutter/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

/// "Updated …" for a repository card.
///
/// Changes within 30 days use a relative phrase. Older changes use a date.
String relativeUpdateLabel(
  AppLocalizations l10n,
  DateTime updatedAt,
  DateTime now,
) {
  final elapsed = now.difference(updatedAt);
  if (elapsed.inMinutes < 1) {
    return l10n.repoCardUpdatedJustNow;
  }
  if (elapsed.inHours < 1) {
    return l10n.repoCardUpdatedMinutes(elapsed.inMinutes);
  }
  if (elapsed.inDays < 1) {
    return l10n.repoCardUpdatedHours(elapsed.inHours);
  }
  if (elapsed.inDays < 30) {
    return l10n.repoCardUpdatedDays(elapsed.inDays);
  }
  return l10n.repoCardUpdatedOn(DateFormat.yMMMd().format(updatedAt.toLocal()));
}
