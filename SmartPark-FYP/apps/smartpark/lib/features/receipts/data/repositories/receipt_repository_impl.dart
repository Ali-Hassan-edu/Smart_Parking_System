import 'package:smartpark/features/receipts/data/datasources/receipt_local_datasource.dart';
import 'package:smartpark/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:smartpark/features/receipts/domain/entities/receipt.dart';
import 'package:smartpark/features/receipts/domain/repositories/receipt_repository.dart';

class ReceiptRepositoryImpl implements ReceiptRepository {
  const ReceiptRepositoryImpl({required this.remote, required this.local});

  final ReceiptRemoteDataSource remote;
  final ReceiptLocalDataSource local;

  @override
  Future<Receipt> getReceipt(String receiptId) {
    throw UnimplementedError(
      'ReceiptRepository.getReceipt is not implemented in Phase 1.',
    );
  }
}
