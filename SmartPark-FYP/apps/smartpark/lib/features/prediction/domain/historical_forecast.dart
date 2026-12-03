class HourForecast {
  const HourForecast({
    required this.hour,
    required this.occupied,
    required this.available,
    required this.samples,
  });

  final int hour;
  final double occupied;
  final double available;
  final int samples;

  double get total => occupied + available;

  String get demand {
    if (samples == 0 || total <= 0) {
      return 'insufficient';
    }
    final ratio = occupied / total;
    if (ratio < 0.4) {
      return 'low';
    }
    if (ratio < 0.7) {
      return 'medium';
    }
    return 'high';
  }
}

List<HourForecast> forecastByHour(
  List<Map<String, dynamic>> snapshots, {
  int? weekday,
}) {
  final occupied = List<double>.filled(24, 0);
  final available = List<double>.filled(24, 0);
  final samples = List<int>.filled(24, 0);
  for (final row in snapshots) {
    final observed = DateTime.tryParse('${row['observed_at']}')?.toUtc();
    if (observed == null) {
      continue;
    }
    final local = observed.add(const Duration(hours: 5));
    if (weekday != null && local.weekday != weekday) {
      continue;
    }
    final hour = local.hour;
    final occupiedCount = (row['occupied_count'] as num?)?.toDouble() ?? 0;
    final availableCount = (row['available_count'] as num?)?.toDouble() ?? 0;
    final capacity = occupiedCount + availableCount;
    occupied[hour] += capacity == 0
        ? 0
        : occupiedCount.clamp(0, capacity).toDouble();
    available[hour] += availableCount < 0 ? 0 : availableCount;
    samples[hour] += 1;
  }
  return [
    for (var hour = 0; hour < 24; hour++)
      HourForecast(
        hour: hour,
        occupied: samples[hour] == 0 ? 0 : occupied[hour] / samples[hour],
        available: samples[hour] == 0 ? 0 : available[hour] / samples[hour],
        samples: samples[hour],
      ),
  ];
}

List<HourForecast> recommendedWindow(List<HourForecast> hours) {
  final usable = hours.where((hour) => hour.samples > 0).toList();
  if (usable.isEmpty) {
    return [];
  }
  usable.sort((a, b) => a.occupied.compareTo(b.occupied));
  final best = usable.first.hour;
  return hours.where((hour) => hour.hour == best || hour.hour == (best + 1) % 24).toList();
}
