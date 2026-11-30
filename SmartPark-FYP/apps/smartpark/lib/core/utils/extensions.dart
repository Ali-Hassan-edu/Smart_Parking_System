extension DateTimeUtc on DateTime {
  DateTime get asUtc => isUtc ? this : toUtc();
}

extension TextTrim on String {
  String get trimmed => trim();
}
