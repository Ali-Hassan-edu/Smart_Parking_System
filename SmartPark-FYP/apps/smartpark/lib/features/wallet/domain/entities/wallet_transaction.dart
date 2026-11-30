import 'package:smartpark/core/enums/payment_status.dart';
import 'package:smartpark/core/enums/transaction_type.dart';
import 'package:smartpark/core/utils/money.dart';

class WalletTransaction {
  const WalletTransaction({
    required this.id,
    required this.walletId,
    required this.amount,
    required this.type,
    required this.status,
    required this.createdAt,
  });

  final String id;
  final String walletId;
  final Money amount;
  final TransactionType type;
  final PaymentStatus status;
  final DateTime createdAt;
}
