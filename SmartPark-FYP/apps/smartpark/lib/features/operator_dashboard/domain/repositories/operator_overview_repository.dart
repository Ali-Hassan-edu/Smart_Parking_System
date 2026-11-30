import 'package:smartpark/features/operator_dashboard/domain/entities/operator_overview.dart';

abstract interface class OperatorOverviewRepository {
  Future<OperatorOverview> loadOverview(String facilityId);
}
