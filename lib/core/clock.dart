import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Current time, read on every call. Tests override this instead of
/// calling `DateTime.now`.
@riverpod
DateTime Function() clock(Ref ref) => DateTime.now;
