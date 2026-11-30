import 'package:smartpark/features/payments/data/datasources/payment_local_datasource.dart';
import 'package:smartpark/features/payments/data/datasources/payment_remote_datasource.dart';
import 'package:smartpark/features/payments/domain/entities/payment.dart';
import 'package:smartpark/features/payments/domain/repositories/payment_repository.dart';

class PaymentRepositoryImpl implements PaymentRepository {
  const PaymentRepositoryImpl({required this.remote, required this.local});

  final PaymentRemoteDataSource remote;
  final PaymentLocalDataSource local;

  @override
  Future<Payment> getPayment(String paymentId) {
    throw UnimplementedError(
      'PaymentRepository.getPayment is not implemented in Phase 1.',
    );
  }
}
