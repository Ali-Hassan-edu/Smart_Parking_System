import 'package:smartpark/core/utils/money.dart';

class Wallet {
  const Wallet({
    required this.id,
    required this.userId,
    required this.balance,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final Money balance;
  final DateTime updatedAt;
}
