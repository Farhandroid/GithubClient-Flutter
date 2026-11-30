/// Short count for a profile stat, such as `1.2k`.
///
/// Truncates toward zero. `1999` is `1.9k`.
String compactCount(int count) {
  final value = count.abs();
  if (value < 1000) {
    return '$count';
  }
  if (value < 1000000) {
    return _scaled(count, value, 1000, 'k');
  }
  return _scaled(count, value, 1000000, 'M');
}

String _scaled(int count, int value, int unit, String suffix) {
  final whole = value ~/ unit;
  final tenth = (value % unit) ~/ (unit ~/ 10);
  final sign = count < 0 ? '-' : '';
  if (tenth == 0) {
    return '$sign$whole$suffix';
  }
  return '$sign$whole.$tenth$suffix';
}
