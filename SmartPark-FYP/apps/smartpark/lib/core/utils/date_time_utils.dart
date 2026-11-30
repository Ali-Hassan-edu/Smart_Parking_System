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
}
