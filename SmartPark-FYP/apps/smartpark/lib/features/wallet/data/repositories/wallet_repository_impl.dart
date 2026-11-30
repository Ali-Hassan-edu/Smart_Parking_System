import 'package:smartpark/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:smartpark/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:smartpark/features/wallet/domain/entities/wallet.dart';
import 'package:smartpark/features/wallet/domain/entities/wallet_transaction.dart';
import 'package:smartpark/features/wallet/domain/repositories/wallet_repository.dart';

class WalletRepositoryImpl implements WalletRepository {
  const WalletRepositoryImpl({required this.remote, required this.local});

  final WalletRemoteDataSource remote;
  final WalletLocalDataSource local;

  @override
  Future<Wallet> getWallet(String userId) {
    throw UnimplementedError(
      'WalletRepository.getWallet is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<WalletTransaction>> listTransactions(String walletId) {
    throw UnimplementedError(
      'WalletRepository.listTransactions is not implemented in Phase 1.',
    );
  }
}
