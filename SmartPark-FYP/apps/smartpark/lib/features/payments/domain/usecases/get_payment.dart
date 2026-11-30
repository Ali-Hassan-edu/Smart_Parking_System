import 'package:smartpark/features/payments/domain/entities/payment.dart';
import 'package:smartpark/features/payments/domain/repositories/payment_repository.dart';

class GetPayment {
  const GetPayment(this.repository);

  final PaymentRepository repository;

  Future<Payment> call(String paymentId) {
    throw UnimplementedError('GetPayment.call is not implemented in Phase 1.');
  }
}
