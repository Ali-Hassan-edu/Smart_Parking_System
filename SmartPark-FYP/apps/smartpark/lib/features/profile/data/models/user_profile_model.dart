import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/profile/domain/entities/user_profile.dart';

class UserProfileModel {
  const UserProfileModel({
    required this.id,
    required this.userId,
    required this.fullName,
    required this.email,
    this.phoneNumber,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String userId;
  final String fullName;
  final String email;
  final String? phoneNumber;
  final DateTime createdAt;
  final DateTime updatedAt;

  factory UserProfileModel.fromJson(Map<String, dynamic> json) {
    return UserProfileModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      fullName: Json.string(json, 'fullName'),
      email: Json.string(json, 'email'),
      phoneNumber: Json.optionalString(json, 'phoneNumber'),
      createdAt: Json.utc(json, 'createdAt'),
      updatedAt: Json.utc(json, 'updatedAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'fullName': fullName,
    'email': email,
    'phoneNumber': phoneNumber,
    'createdAt': createdAt.toUtc().toIso8601String(),
    'updatedAt': updatedAt.toUtc().toIso8601String(),
  };

  UserProfile toEntity() {
    return UserProfile(
      id: id,
      userId: userId,
      fullName: fullName,
      email: email,
      phoneNumber: phoneNumber,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }
}
