import 'package:smartpark/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:smartpark/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:smartpark/features/notifications/domain/entities/notification.dart';
import 'package:smartpark/features/notifications/domain/repositories/notification_repository.dart';

class NotificationRepositoryImpl implements NotificationRepository {
  const NotificationRepositoryImpl({required this.remote, required this.local});

  final NotificationRemoteDataSource remote;
  final NotificationLocalDataSource local;

  @override
  Future<List<Notification>> listNotifications(String userId) {
    throw UnimplementedError(
      'NotificationRepository.listNotifications is not implemented in Phase 1.',
    );
  }
}
