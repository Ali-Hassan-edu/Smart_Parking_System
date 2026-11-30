import 'package:smartpark/core/enums/payment_status.dart';
import 'package:smartpark/core/enums/transaction_type.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/payments/domain/entities/payment.dart';

class PaymentModel {
  const PaymentModel({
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

  factory PaymentModel.fromJson(Map<String, dynamic> json) {
    return PaymentModel(
      id: Json.string(json, 'id'),
      sessionId: Json.string(json, 'sessionId'),
      userId: Json.string(json, 'userId'),
      amount: Json.money(json, 'amount'),
      status: Json.enumeration(PaymentStatus.values, json, 'status'),
      type: Json.enumeration(TransactionType.values, json, 'type'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'sessionId': sessionId,
    'userId': userId,
    'amount': amount.toJson(),
    'status': status.name,
    'type': type.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Payment toEntity() {
    return Payment(
      id: id,
      sessionId: sessionId,
      userId: userId,
      amount: amount,
      status: status,
      type: type,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
