import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/receipts/data/datasources/receipt_local_datasource.dart';
import 'package:smartpark/features/receipts/data/datasources/receipt_remote_datasource.dart';
import 'package:smartpark/features/receipts/data/parking_receipt_document.dart';
import 'package:smartpark/features/receipts/data/receipt_export.dart';
import 'package:smartpark/features/receipts/data/repositories/receipt_repository_impl.dart';
import 'package:smartpark/features/receipts/domain/repositories/receipt_repository.dart';
import 'package:smartpark/features/receipts/presentation/states/receipt_state.dart';
import 'package:smartpark/features/receipts/domain/usecases/get_receipt.dart';

/// The driver route carries a receipt ID; get_parking_receipt expects a booking ID.
final parkingReceiptDocumentProvider = FutureProvider.autoDispose
    .family<ParkingReceiptDocument?, String>((ref, id) {
      ref.watch(authSessionControllerProvider);
      return SupabaseGateway.guard(() async {
        final row = await SupabaseGateway.requireClient()
            .from('receipts')
            .select('reference_code, created_at, payload')
            .eq('id', id)
            .maybeSingle();
        if (row == null) return null;
        return ParkingReceiptDocument(
          reference: row['reference_code'] as String,
          createdAt: row['created_at'],
          payload: Map<String, dynamic>.from(row['payload'] as Map),
        );
      });
    });

final receiptExportProvider = Provider<ReceiptExport>((ref) {
  return const ReceiptExport();
});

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
