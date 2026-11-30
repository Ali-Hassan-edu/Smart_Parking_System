import 'package:smartpark/core/enums/account_status.dart';
import 'package:smartpark/core/enums/user_role.dart';

class User {
  const User({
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
}
