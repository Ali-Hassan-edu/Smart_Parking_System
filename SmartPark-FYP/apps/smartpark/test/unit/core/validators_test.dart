import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/utils/validators.dart';

void main() {
  test('email validator rejects an empty address', () {
    expect(Validators.email(''), 'Email is required.');
  });

  test('email validator accepts a normal address', () {
    expect(Validators.email('driver@smartpark.local'), isNull);
  });

  test('password validator enforces the minimum length', () {
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('long-enough'), isNull);
  });
}
