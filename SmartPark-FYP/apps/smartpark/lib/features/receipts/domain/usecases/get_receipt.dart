import 'package:smartpark/features/receipts/domain/entities/receipt.dart';
import 'package:smartpark/features/receipts/domain/repositories/receipt_repository.dart';

class GetReceipt {
  const GetReceipt(this.repository);

  final ReceiptRepository repository;

  Future<Receipt> call(String receiptId) {
    throw UnimplementedError('GetReceipt.call is not implemented in Phase 1.');
  }
}
