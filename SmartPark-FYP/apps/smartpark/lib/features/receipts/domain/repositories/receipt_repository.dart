import 'package:smartpark/features/receipts/domain/entities/receipt.dart';

abstract interface class ReceiptRepository {
  Future<Receipt> getReceipt(String receiptId);
}
