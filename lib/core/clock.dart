import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'clock.g.dart';

/// Current time. Tests override this instead of calling `DateTime.now`.
@riverpod
DateTime clock(Ref ref) => DateTime.now();
