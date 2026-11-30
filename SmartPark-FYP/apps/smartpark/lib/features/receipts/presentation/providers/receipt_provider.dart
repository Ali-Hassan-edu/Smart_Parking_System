import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/receipts/data/datasources/receipt_local_datasource.dart';
import 'package:smartpark/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:smartpark/features/receipts/data/repositories/receipt_repository_impl.dart';
import 'package:smartpark/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:smartpark/features/receipts/presentation/states/receipt_state.dart';
import 'package:smartpark/features/receipts/domain/usecases/get_receipt.dart';

final getReceiptProvider = Provider<GetReceipt>((ref) {
  return GetReceipt(ref.watch(receiptRepositoryProvider));
});

final receiptRepositoryProvider = Provider<ReceiptRepository>((ref) {
  return ReceiptRepositoryImpl(
    remote: ReceiptRemoteDataSource(ref.watch(apiClientProvider)),
    local: const ReceiptLocalDataSource(),
  );
});

class ReceiptController extends Notifier<ReceiptState> {
  @override
  ReceiptState build() => const ReceiptState.initial();

  void markUnavailable() {
    state = const ReceiptState(
      errorMessage: 'receipts is not implemented in Phase 1.',
    );
  }
}

final receiptControllerProvider =
    NotifierProvider<ReceiptController, ReceiptState>(ReceiptController.new);
