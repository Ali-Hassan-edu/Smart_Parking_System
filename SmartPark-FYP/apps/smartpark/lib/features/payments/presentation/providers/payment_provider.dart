import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/payments/data/datasources/payment_local_datasource.dart';
import 'package:smartpark/features/payments/data/datasources/payment_remote_datasource.dart';
import 'package:smartpark/features/payments/data/repositories/payment_repository_impl.dart';
import 'package:smartpark/features/payments/domain/repositories/payment_repository.dart';
import 'package:smartpark/features/payments/presentation/states/payment_state.dart';
import 'package:smartpark/features/payments/domain/usecases/get_payment.dart';

final getPaymentProvider = Provider<GetPayment>((ref) {
  return GetPayment(ref.watch(paymentRepositoryProvider));
});

final paymentRepositoryProvider = Provider<PaymentRepository>((ref) {
  return PaymentRepositoryImpl(
    remote: PaymentRemoteDataSource(ref.watch(apiClientProvider)),
    local: const PaymentLocalDataSource(),
  );
});

class PaymentController extends Notifier<PaymentState> {
  @override
  PaymentState build() => const PaymentState.initial();

  void markUnavailable() {
    state = const PaymentState(
      errorMessage: 'payments is not implemented in Phase 1.',
    );
  }
}

final paymentControllerProvider =
    NotifierProvider<PaymentController, PaymentState>(PaymentController.new);
