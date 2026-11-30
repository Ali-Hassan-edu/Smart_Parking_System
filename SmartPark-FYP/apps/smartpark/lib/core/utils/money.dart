import 'package:smartpark/core/constants/app_constants.dart';

/// Monetary amount in minor currency units. 1050 USD minor units is 10.50.
class Money {
  const Money(
    this.minorUnits, {
    this.currencyCode = AppConstants.defaultCurrency,
  });

  factory Money.fromJson(Map<String, dynamic> json) {
    final minorUnits = json['minorUnits'];
    final currencyCode = json['currencyCode'];
    if (minorUnits is! int) {
      throw const FormatException('Expected integer minorUnits.');
    }
    return Money(
      minorUnits,
      currencyCode: currencyCode is String && currencyCode.isNotEmpty
          ? currencyCode
          : AppConstants.defaultCurrency,
    );
  }

  final int minorUnits;
  final String currencyCode;

  Map<String, dynamic> toJson() => {
    'minorUnits': minorUnits,
    'currencyCode': currencyCode,
  };
}
