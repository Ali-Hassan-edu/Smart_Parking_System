abstract final class DurationFormatter {
  static String hoursAndMinutes(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours == 0) {
      return '$minutes min';
    }
    return '$hours h $minutes min';
  }
}
