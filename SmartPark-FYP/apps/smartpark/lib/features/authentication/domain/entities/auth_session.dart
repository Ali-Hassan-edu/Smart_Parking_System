import 'package:smartpark/core/enums/user_role.dart';

class AuthSession {
  const AuthSession({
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

  bool get isCurrent => token.isNotEmpty && expiresAt.isAfter(DateTime.now());
}
