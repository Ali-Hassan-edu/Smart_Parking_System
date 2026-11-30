import 'package:smartpark/features/notifications/domain/entities/notification.dart';
import 'package:smartpark/features/notifications/domain/repositories/notification_repository.dart';

class ListNotifications {
  const ListNotifications(this.repository);

  final NotificationRepository repository;

  Future<List<Notification>> call(String userId) {
    throw UnimplementedError(
      'ListNotifications.call is not implemented in Phase 1.',
    );
  }
}
