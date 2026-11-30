import 'package:smartpark/features/wallet/domain/entities/wallet.dart';
import 'package:smartpark/features/wallet/domain/entities/wallet_transaction.dart';

abstract interface class WalletRepository {
  Future<Wallet> getWallet(String userId);
  Future<List<WalletTransaction>> listTransactions(String walletId);
}
