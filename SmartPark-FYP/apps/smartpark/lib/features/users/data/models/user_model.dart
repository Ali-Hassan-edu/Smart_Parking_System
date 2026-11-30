import 'package:smartpark/core/enums/account_status.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/users/domain/entities/user.dart';

class UserModel {
  const UserModel({
    required this.id,
    required this.email,
    required this.fullName,
    required this.role,
    required this.status,
    this.phoneNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String email;
  final String fullName;
  final UserRole role;
  final AccountStatus status;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: Json.string(json, 'id'),
      email: Json.string(json, 'email'),
      fullName: Json.string(json, 'fullName'),
      role: Json.enumeration(UserRole.values, json, 'role'),
      status: Json.enumeration(AccountStatus.values, json, 'status'),
      phoneNumber: Json.optionalString(json, 'phoneNumber'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'fullName': fullName,
    'role': role.name,
    'status': status.name,
    'phoneNumber': phoneNumber,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  User toEntity() {
    return User(
      id: id,
      email: email,
      fullName: fullName,
      role: role,
      status: status,
      phoneNumber: phoneNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
