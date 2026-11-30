import 'package:smartpark/features/alerts/data/datasources/alert_local_datasource.dart';
import 'package:smartpark/features/alerts/data/datasources/alert_remote_datasource.dart';
import 'package:smartpark/features/alerts/domain/entities/alert.dart';
import 'package:smartpark/features/alerts/domain/repositories/alert_repository.dart';

class AlertRepositoryImpl implements AlertRepository {
  const AlertRepositoryImpl({required this.remote, required this.local});

  final AlertRemoteDataSource remote;
  final AlertLocalDataSource local;

  @override
  Future<List<Alert>> listAlerts(String facilityId) {
    throw UnimplementedError(
      'AlertRepository.listAlerts is not implemented in Phase 1.',
    );
  }
}
