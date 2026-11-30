import 'package:smartpark/features/admin_dashboard/domain/entities/admin_overview.dart';

abstract interface class AdminOverviewRepository {
  Future<AdminOverview> loadOverview(String facilityId);
}
