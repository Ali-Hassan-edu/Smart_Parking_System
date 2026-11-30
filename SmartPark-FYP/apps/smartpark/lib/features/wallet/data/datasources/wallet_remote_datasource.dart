import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/wallet/data/models/wallet_model.dart';

class WalletRemoteDataSource {
  const WalletRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<WalletModel>> fetchAll() {
    throw UnimplementedError(
      'WalletRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
