import 'package:smartpark/features/payments/data/models/payment_model.dart';

class PaymentLocalDataSource {
  const PaymentLocalDataSource();

  Future<void> cache(List<PaymentModel> items) {
    throw UnimplementedError(
      'PaymentLocalDataSource.cache is not implemented in Phase 1.',
    );
  }
}
