import 'package:smartpark/features/admin_dashboard/domain/entities/admin_overview.dart';
import 'package:smartpark/features/admin_dashboard/domain/repositories/admin_overview_repository.dart';

class LoadAdminOverview {
  const LoadAdminOverview(this.repository);

  final AdminOverviewRepository repository;

  Future<AdminOverview> call(String facilityId) {
    throw UnimplementedError(
      'LoadAdminOverview.call is not implemented in Phase 1.',
    );
  }
}
