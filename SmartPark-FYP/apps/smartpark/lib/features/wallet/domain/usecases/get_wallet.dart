import 'package:smartpark/features/wallet/domain/entities/wallet.dart';
import 'package:smartpark/features/wallet/domain/repositories/wallet_repository.dart';

class GetWallet {
  const GetWallet(this.repository);

  final WalletRepository repository;

  Future<Wallet> call(String userId) {
    throw UnimplementedError('GetWallet.call is not implemented in Phase 1.');
  }
}
