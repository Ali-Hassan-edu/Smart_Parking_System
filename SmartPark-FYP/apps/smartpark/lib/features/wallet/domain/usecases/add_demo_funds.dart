import 'package:smartpark/features/wallet/domain/entities/wallet.dart';
import 'package:smartpark/features/wallet/domain/repositories/wallet_repository.dart';

class AddDemoFunds {
  const AddDemoFunds(this.repository);

  final WalletRepository repository;

  Future<Wallet> call({required String userId, required int minorUnits}) {
    throw UnimplementedError(
      'AddDemoFunds.call is not implemented in Phase 1.',
    );
  }
}
