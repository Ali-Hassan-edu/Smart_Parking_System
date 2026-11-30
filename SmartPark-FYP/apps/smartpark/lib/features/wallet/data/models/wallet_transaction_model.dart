import 'package:smartpark/core/enums/payment_status.dart';
import 'package:smartpark/core/enums/transaction_type.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/wallet/domain/entities/wallet_transaction.dart';

class WalletTransactionModel {
  const WalletTransactionModel({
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

  factory WalletTransactionModel.fromJson(Map<String, dynamic> json) {
    return WalletTransactionModel(
      id: Json.string(json, 'id'),
      walletId: Json.string(json, 'walletId'),
      amount: Json.money(json, 'amount'),
      type: Json.enumeration(TransactionType.values, json, 'type'),
      status: Json.enumeration(PaymentStatus.values, json, 'status'),
      createdAt: Json.utc(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'walletId': walletId,
    'amount': amount.toJson(),
    'type': type.name,
    'status': status.name,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  WalletTransaction toEntity() {
    return WalletTransaction(
      id: id,
      walletId: walletId,
      amount: amount,
      type: type,
      status: status,
      createdAt: createdAt,
    );
  }
}
