import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/receipts/domain/entities/receipt.dart';

class ReceiptModel {
  const ReceiptModel({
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

  factory ReceiptModel.fromJson(Map<String, dynamic> json) {
    return ReceiptModel(
      id: Json.string(json, 'id'),
      paymentId: Json.string(json, 'paymentId'),
      sessionId: Json.string(json, 'sessionId'),
      userId: Json.string(json, 'userId'),
      total: Json.money(json, 'total'),
      issuedAt: Json.utc(json, 'issuedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'paymentId': paymentId,
    'sessionId': sessionId,
    'userId': userId,
    'total': total.toJson(),
    'issuedAt': issuedAt.toUtc().toIso8601String(),
  };

  Receipt toEntity() {
    return Receipt(
      id: id,
      paymentId: paymentId,
      sessionId: sessionId,
      userId: userId,
      total: total,
      issuedAt: issuedAt,
    );
  }
}
