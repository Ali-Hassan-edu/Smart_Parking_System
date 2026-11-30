import 'package:smartpark/features/payments/domain/entities/payment.dart';

abstract interface class PaymentRepository {
  Future<Payment> getPayment(String paymentId);
}
