import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  static DateTime asUtc(DateTime value) => value.toUtc();

  static String isoUtc(DateTime value) => value.toUtc().toIso8601String();

  static String formatDate(DateTime value, {String locale = 'en_US'}) {
    return DateFormat.yMMMd(locale).format(value.toLocal());
  }

  static String formatTime(DateTime value, {String locale = 'en_US'}) {
    return DateFormat.jm(locale).format(value.toLocal());
  }

  static String formatMonth(DateTime value, {String locale = 'en_US'}) {
    return DateFormat.yMMMM(locale).format(value);
  }

  static String formatDayHeading(DateTime value, {String locale = 'en_US'}) {
    return DateFormat('EEEE, d MMMM', locale).format(value);
  }

  static String formatRange(DateTime start, DateTime end, {String locale = 'en_US'}) {
    final localStart = start.toLocal();
    final localEnd = end.toLocal();
    final sameDay = localStart.year == localEnd.year && localStart.month == localEnd.month && localStart.day == localEnd.day;
    if (sameDay) {
      return '${formatTime(localStart, locale: locale)} – ${formatTime(localEnd, locale: locale)}';
    }
    return '${formatDate(localStart, locale: locale)}, ${formatTime(localStart, locale: locale)} – ${formatDate(localEnd, locale: locale)}, ${formatTime(localEnd, locale: locale)}';
  }

  static String words(String raw) {
    final spaced = raw.replaceAll('_', ' ').replaceAllMapped(
      RegExp(r'([a-z])([A-Z])'),
      (match) => '${match[1]} ${match[2]}',
    );
    return spaced
        .split(RegExp(r'\s+'))
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}')
        .join(' ');
  }

  static String presentValue(Object? raw) {
    final text = '${raw ?? ''}'.trim();
    if (text.isEmpty) {
      return '—';
    }
    final parsed = DateTime.tryParse(text) ?? DateTime.tryParse(text.replaceFirst(' ', 'T'));
    if (parsed != null && text.length >= 16 && (text.contains('-') || text.contains('T'))) {
      return '${formatDate(parsed)} · ${formatTime(parsed)}';
    }
    if (RegExp(r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-').hasMatch(text)) {
      return text.substring(0, 8);
    }
    if (RegExp(r'^[a-z][a-z0-9_]*$').hasMatch(text)) {
      return words(text);
    }
    return text;
  }
}
