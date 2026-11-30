import 'package:smartpark/features/driver_dashboard/domain/entities/driver_overview.dart';
import 'package:smartpark/features/driver_dashboard/domain/repositories/driver_overview_repository.dart';

class LoadDriverOverview {
  const LoadDriverOverview(this.repository);

  final DriverOverviewRepository repository;

  Future<DriverOverview> call(String userId) {
    throw UnimplementedError(
      'LoadDriverOverview.call is not implemented in Phase 1.',
    );
  }
}
