class DateRangeModel {
  const DateRangeModel({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  bool contains(DateTime value) {
    final utc = value.toUtc();
    return !utc.isBefore(start.toUtc()) && !utc.isAfter(end.toUtc());
  }
}
