import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/support/domain/entities/support_request.dart';

class SupportRequestModel {
  const SupportRequestModel({
    required this.id,
    required this.userId,
    required this.subject,
    required this.message,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String subject;
  final String message;
  final DateTime createdAt;

  factory SupportRequestModel.fromJson(Map<String, dynamic> json) {
    return SupportRequestModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      subject: Json.string(json, 'subject'),
      message: Json.string(json, 'message'),
      createdAt: Json.utc(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'subject': subject,
    'message': message,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  SupportRequest toEntity() {
    return SupportRequest(
      id: id,
      userId: userId,
      subject: subject,
      message: message,
      createdAt: createdAt,
    );
  }
}
