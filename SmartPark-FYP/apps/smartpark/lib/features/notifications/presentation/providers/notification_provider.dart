import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/notifications/data/datasources/notification_local_datasource.dart';
import 'package:smartpark/features/notifications/data/datasources/notification_remote_datasource.dart';
import 'package:smartpark/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:smartpark/features/notifications/domain/repositories/notification_repository.dart';
import 'package:smartpark/features/notifications/presentation/states/notification_state.dart';
import 'package:smartpark/features/notifications/domain/usecases/list_notifications.dart';

final listNotificationsProvider = Provider<ListNotifications>((ref) {
  return ListNotifications(ref.watch(notificationRepositoryProvider));
});

final notificationRepositoryProvider = Provider<NotificationRepository>((ref) {
  return NotificationRepositoryImpl(
    remote: NotificationRemoteDataSource(ref.watch(apiClientProvider)),
    local: const NotificationLocalDataSource(),
  );
});

class NotificationController extends Notifier<NotificationState> {
  @override
  NotificationState build() => const NotificationState.initial();

  void markUnavailable() {
    state = const NotificationState(
      errorMessage: 'notifications is not implemented in Phase 1.',
    );
  }
}

final notificationControllerProvider =
    NotifierProvider<NotificationController, NotificationState>(
      NotificationController.new,
    );
