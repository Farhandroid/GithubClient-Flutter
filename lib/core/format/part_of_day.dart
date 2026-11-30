/// Part of the day, used for the list greeting.
enum PartOfDay {
  morning,
  afternoon,
  evening;

  /// 05:00–11:59 is morning, 12:00–17:59 afternoon, everything else evening.
  static PartOfDay of(DateTime time) {
    final hour = time.hour;
    if (hour >= 5 && hour < 12) {
      return PartOfDay.morning;
    }
    if (hour >= 12 && hour < 18) {
      return PartOfDay.afternoon;
    }
    return PartOfDay.evening;
  }
}
