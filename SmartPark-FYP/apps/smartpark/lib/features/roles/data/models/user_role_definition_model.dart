import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/roles/domain/entities/user_role_definition.dart';

class UserRoleDefinitionModel {
  const UserRoleDefinitionModel({
    required this.id,
    required this.name,
    required this.description,
    required this.permissions,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String description;
  final List<String> permissions;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserRoleDefinitionModel.fromJson(Map<String, dynamic> json) {
    return UserRoleDefinitionModel(
      id: Json.string(json, 'id'),
      name: Json.string(json, 'name'),
      description: Json.string(json, 'description'),
      permissions: Json.stringList(json, 'permissions'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'description': description,
    'permissions': permissions,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  UserRoleDefinition toEntity() {
    return UserRoleDefinition(
      id: id,
      name: name,
      description: description,
      permissions: permissions,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
