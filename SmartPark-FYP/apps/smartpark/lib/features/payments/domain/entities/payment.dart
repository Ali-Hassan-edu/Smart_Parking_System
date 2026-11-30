import 'package:smartpark/core/enums/payment_status.dart';
import 'package:smartpark/core/enums/transaction_type.dart';
import 'package:smartpark/core/utils/money.dart';

class Payment {
  const Payment({
    required this.id,
    required this.sessionId,
    required this.userId,
    required this.amount,
    required this.status,
    required this.type,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String sessionId;
  final String userId;
  final Money amount;
  final PaymentStatus status;
  final TransactionType type;
  final DateTime createdAt;
  final DateTime updatedAt;
}
