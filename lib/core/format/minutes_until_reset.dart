/// Whole minutes until [resetAt], never less than 1.
///
/// Truncates. A reset 90 seconds away is 1 minute.
int minutesUntilReset(DateTime resetAt, DateTime now) {
  final minutes = resetAt.difference(now).inMinutes;
  if (minutes < 1) {
    return 1;
  }
  return minutes;
}
