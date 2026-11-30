import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/profile/data/models/user_profile_model.dart';

class UserProfileRemoteDataSource {
  const UserProfileRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<UserProfileModel>> fetchAll() {
    throw UnimplementedError(
      'UserProfileRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
