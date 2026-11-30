import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/roles/data/models/user_role_definition_model.dart';

class UserRoleDefinitionRemoteDataSource {
  const UserRoleDefinitionRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<UserRoleDefinitionModel>> fetchAll() {
    throw UnimplementedError(
      'UserRoleDefinitionRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
