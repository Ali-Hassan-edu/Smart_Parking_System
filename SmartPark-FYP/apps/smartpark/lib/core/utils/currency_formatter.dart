import 'package:intl/intl.dart';
import 'package:smartpark/core/constants/app_constants.dart';

class CurrencyFormatter {
  const CurrencyFormatter({
    this.currencyCode = AppConstants.defaultCurrency,
    this.locale = 'en_US',
  });

  final String currencyCode;
  final String locale;

  String formatMinorUnits(int minorUnits) {
    final major = minorUnits / 100;
    return NumberFormat.simpleCurrency(
      name: currencyCode,
      locale: locale,
    ).format(major);
  }
}
