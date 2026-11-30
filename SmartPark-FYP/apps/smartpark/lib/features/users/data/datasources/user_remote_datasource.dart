import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/users/data/models/user_model.dart';

class UserRemoteDataSource {
  const UserRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<UserModel>> fetchAll() {
    throw UnimplementedError(
      'UserRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
