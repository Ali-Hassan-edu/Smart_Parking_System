import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/receipts/data/models/receipt_model.dart';

class ReceiptRemoteDataSource {
  const ReceiptRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ReceiptModel>> fetchAll() {
    throw UnimplementedError(
      'ReceiptRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
