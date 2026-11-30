import 'package:smartpark/features/roles/domain/entities/user_role_definition.dart';
import 'package:smartpark/features/roles/domain/repositories/user_role_definition_repository.dart';

class ListRoles {
  const ListRoles(this.repository);

  final UserRoleDefinitionRepository repository;

  Future<List<UserRoleDefinition>> call() {
    throw UnimplementedError('ListRoles.call is not implemented in Phase 1.');
  }
}
