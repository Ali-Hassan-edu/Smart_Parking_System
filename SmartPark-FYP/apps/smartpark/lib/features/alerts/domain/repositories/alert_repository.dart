import 'package:smartpark/features/alerts/domain/entities/alert.dart';

abstract interface class AlertRepository {
  Future<List<Alert>> listAlerts(String facilityId);
}
