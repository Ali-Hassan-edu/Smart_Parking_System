import 'package:smartpark/features/alerts/domain/entities/alert.dart';
import 'package:smartpark/features/alerts/domain/repositories/alert_repository.dart';

class ListAlerts {
  const ListAlerts(this.repository);

  final AlertRepository repository;

  Future<List<Alert>> call(String facilityId) {
    throw UnimplementedError('ListAlerts.call is not implemented in Phase 1.');
  }
}
