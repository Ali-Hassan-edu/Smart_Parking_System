import 'package:smartpark/features/driver_dashboard/domain/entities/driver_overview.dart';

abstract interface class DriverOverviewRepository {
  Future<DriverOverview> loadOverview(String userId);
}
