import 'package:smartpark/features/roles/data/datasources/user_role_definition_local_datasource.dart';
import 'package:smartpark/features/roles/data/datasources/user_role_definition_remote_datasource.dart';
import 'package:smartpark/features/roles/domain/entities/user_role_definition.dart';
import 'package:smartpark/features/roles/domain/repositories/user_role_definition_repository.dart';

class UserRoleDefinitionRepositoryImpl implements UserRoleDefinitionRepository {
  const UserRoleDefinitionRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final UserRoleDefinitionRemoteDataSource remote;
  final UserRoleDefinitionLocalDataSource local;

  @override
  Future<List<UserRoleDefinition>> listRoles() {
    throw UnimplementedError(
      'UserRoleDefinitionRepository.listRoles is not implemented in Phase 1.',
    );
  }
}
