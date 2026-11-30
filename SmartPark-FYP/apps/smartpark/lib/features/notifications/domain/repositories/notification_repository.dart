import 'package:smartpark/features/notifications/domain/entities/notification.dart';

abstract interface class NotificationRepository {
  Future<List<Notification>> listNotifications(String userId);
}
