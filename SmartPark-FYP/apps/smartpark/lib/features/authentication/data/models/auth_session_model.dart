import 'dart:convert';

import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/features/authentication/domain/entities/auth_session.dart';

class AuthSessionModel {
  const AuthSessionModel({
    required this.userId,
    required this.role,
    required this.expiresAt,
    required this.token,
    required this.email,
    required this.fullName,
  });

  final String userId;
  final UserRole role;
  final DateTime expiresAt;
  final String token;
  final String email;
  final String fullName;

  factory AuthSessionModel.fromApi(Map<String, dynamic> json) {
    final user = Map<String, dynamic>.from(json['user'] as Map);
    return AuthSessionModel(
      userId: user['id'].toString(),
      role: UserRole.values.byName(user['role'].toString()),
      expiresAt: DateTime.parse(json['expiresAt'].toString()),
      token: json['token'].toString(),
      email: user['email'].toString(),
      fullName: user['fullName'].toString(),
    );
  }

  factory AuthSessionModel.fromJson(Map<String, dynamic> json) {
    return AuthSessionModel(
      userId: json['userId'].toString(),
      role: UserRole.values.byName(json['role'].toString()),
      expiresAt: DateTime.parse(json['expiresAt'].toString()),
      token: json['token']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      fullName: json['fullName']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
    'userId': userId,
    'role': role.name,
    'expiresAt': expiresAt.toUtc().toIso8601String(),
    'token': token,
    'email': email,
    'fullName': fullName,
  };

  String encode() => jsonEncode(toJson());

  AuthSession toEntity() {
    return AuthSession(
      userId: userId,
      role: role,
      expiresAt: expiresAt,
      token: token,
      email: email,
      fullName: fullName,
    );
  }
}
