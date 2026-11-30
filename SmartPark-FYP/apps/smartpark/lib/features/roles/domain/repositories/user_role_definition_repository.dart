import 'package:smartpark/features/roles/domain/entities/user_role_definition.dart';

abstract interface class UserRoleDefinitionRepository {
  Future<List<UserRoleDefinition>> listRoles();
}
