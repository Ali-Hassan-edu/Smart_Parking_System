import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/payments/data/models/payment_model.dart';

class PaymentRemoteDataSource {
  const PaymentRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<PaymentModel>> fetchAll() {
    throw UnimplementedError(
      'PaymentRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
