import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/wallet/data/datasources/wallet_local_datasource.dart';
import 'package:smartpark/features/wallet/data/datasources/wallet_remote_datasource.dart';
import 'package:smartpark/features/wallet/data/repositories/wallet_repository_impl.dart';
import 'package:smartpark/features/wallet/domain/repositories/wallet_repository.dart';
import 'package:smartpark/features/wallet/presentation/states/wallet_state.dart';
import 'package:smartpark/features/wallet/domain/usecases/get_wallet.dart';
import 'package:smartpark/features/wallet/domain/usecases/add_demo_funds.dart';

final getWalletProvider = Provider<GetWallet>((ref) {
  return GetWallet(ref.watch(walletRepositoryProvider));
});

final addDemoFundsProvider = Provider<AddDemoFunds>((ref) {
  return AddDemoFunds(ref.watch(walletRepositoryProvider));
});

final walletRepositoryProvider = Provider<WalletRepository>((ref) {
  return WalletRepositoryImpl(
    remote: WalletRemoteDataSource(ref.watch(apiClientProvider)),
    local: const WalletLocalDataSource(),
  );
});

class WalletController extends Notifier<WalletState> {
  @override
  WalletState build() => const WalletState.initial();

  void markUnavailable() {
    state = const WalletState(
      errorMessage: 'wallet is not implemented in Phase 1.',
    );
  }
}

final walletControllerProvider =
    NotifierProvider<WalletController, WalletState>(WalletController.new);
