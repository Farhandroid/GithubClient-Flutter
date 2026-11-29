/// Whole minutes until [resetAt], rounded up.
///
/// A reset 90 seconds away is 2 minutes. Zero means [resetAt] has passed.
int minutesUntilReset(DateTime resetAt, DateTime now) {
  final remaining = resetAt.difference(now).inMicroseconds;
  if (remaining <= 0) {
    return 0;
  }
  const minute = 60 * 1000 * 1000;
  return (remaining + minute - 1) ~/ minute;
}
