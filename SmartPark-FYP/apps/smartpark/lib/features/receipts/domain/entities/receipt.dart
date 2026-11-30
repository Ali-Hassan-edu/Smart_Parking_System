import 'package:smartpark/core/utils/money.dart';

class Receipt {
  const Receipt({
    required this.id,
    required this.paymentId,
    required this.sessionId,
    required this.userId,
    required this.total,
    required this.issuedAt,
  });

  final String id;
  final String paymentId;
  final String sessionId;
  final String userId;
  final Money total;
  final DateTime issuedAt;
}
