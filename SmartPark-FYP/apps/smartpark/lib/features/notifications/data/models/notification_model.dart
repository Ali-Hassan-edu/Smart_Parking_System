import 'package:smartpark/core/enums/notification_type.dart';
import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/notifications/domain/entities/notification.dart';

class NotificationModel {
  const NotificationModel({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.type,
    required this.isRead,
    required this.createdAt,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final NotificationType type;
  final bool isRead;
  final DateTime createdAt;

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    return NotificationModel(
      id: Json.string(json, 'id'),
      userId: Json.string(json, 'userId'),
      title: Json.string(json, 'title'),
      body: Json.string(json, 'body'),
      type: Json.enumeration(NotificationType.values, json, 'type'),
      isRead: Json.boolean(json, 'isRead'),
      createdAt: Json.utc(json, 'createdAt'),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'userId': userId,
    'title': title,
    'body': body,
    'type': type.name,
    'isRead': isRead,
    'createdAt': createdAt.toUtc().toIso8601String(),
  };

  Notification toEntity() {
    return Notification(
      id: id,
      userId: userId,
      title: title,
      body: body,
      type: type,
      isRead: isRead,
      createdAt: createdAt,
    );
  }
}
