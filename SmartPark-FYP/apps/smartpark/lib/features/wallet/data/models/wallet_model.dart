import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/core/utils/money.dart';
import 'package:smartpark/features/wallet/domain/entities/wallet.dart';

class WalletModel {
  const WalletModel({
    required this.id,
    required this.userId,
    required this.balance,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final Money balance;
  final DateTime updatedAt;

  factory WalletModel.fromJson(Map<String, dynamic> json) {
    return WalletModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      balance: Json.money(json, 'balance'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'balance': balance.toJson(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  Wallet toEntity() {
    return Wallet(
      id: id,
      userId: userId,
      balance: balance,
      updatedAt: updatedAt,
    );
  }
}
