import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/notifications/data/models/notification_model.dart';

class NotificationRemoteDataSource {
  const NotificationRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<NotificationModel>> fetchAll() {
    throw UnimplementedError(
      'NotificationRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
