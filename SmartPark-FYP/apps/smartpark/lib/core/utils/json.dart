import 'package:smartpark/core/utils/money.dart';

abstract final class Json {
  static String string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      throw FormatException('Expected string for $key.');
    }
    return value;
  }

  static String? optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException('Expected string for $key.');
    }
    return value;
  }

  static int integer(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Expected int for $key.');
    }
    return value;
  }

  static bool boolean(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! bool) {
      throw FormatException('Expected bool for $key.');
    }
    return value;
  }

  static DateTime utc(Map<String, dynamic> json, String key) {
    return DateTime.parse(string(json, key)).toUtc();
  }

  static DateTime? optionalUtc(Map<String, dynamic> json, String key) {
    final value = optionalString(json, key);
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.parse(value).toUtc();
  }

  static T enumeration<T extends Enum>(
    List<T> values,
    Map<String, dynamic> json,
    String key,
  ) {
    final name = string(json, key);
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }
    throw FormatException('Unknown value for $key.');
  }

  static Money money(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! Map) {
      throw FormatException('Expected money object for $key.');
    }
    return Money.fromJson(Map<String, dynamic>.from(value));
  }

  static List<String> stringList(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! List) {
      throw FormatException('Expected list for $key.');
    }
    final items = <String>[];
    for (final item in value) {
      if (item is! String) {
        throw FormatException('Expected string list for $key.');
      }
      items.add(item);
    }
    return items;
  }
}
