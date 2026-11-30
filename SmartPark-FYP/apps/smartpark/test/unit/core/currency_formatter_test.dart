import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/utils/currency_formatter.dart';

void main() {
  test('formats minor units as major currency', () {
    final formatted = const CurrencyFormatter().formatMinorUnits(1050);
    expect(formatted, contains('10.50'));
  });
}
