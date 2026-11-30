import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/providers/api_provider.dart';
import 'package:smartpark/features/alerts/data/datasources/alert_local_datasource.dart';
import 'package:smartpark/features/alerts/data/datasources/alert_remote_datasource.dart';
import 'package:smartpark/features/alerts/data/repositories/alert_repository_impl.dart';
import 'package:smartpark/features/alerts/domain/repositories/alert_repository.dart';
import 'package:smartpark/features/alerts/presentation/states/alert_state.dart';
import 'package:smartpark/features/alerts/domain/usecases/list_alerts.dart';

final listAlertsProvider = Provider<ListAlerts>((ref) {
  return ListAlerts(ref.watch(alertRepositoryProvider));
});

final alertRepositoryProvider = Provider<AlertRepository>((ref) {
  return AlertRepositoryImpl(
    remote: AlertRemoteDataSource(ref.watch(apiClientProvider)),
    local: const AlertLocalDataSource(),
  );
});

class AlertController extends Notifier<AlertState> {
  @override
  AlertState build() => const AlertState.initial();

  void markUnavailable() {
    state = const AlertState(
      errorMessage: 'alerts is not implemented in Phase 1.',
    );
  }
}

final alertControllerProvider = NotifierProvider<AlertController, AlertState>(
  AlertController.new,
);
