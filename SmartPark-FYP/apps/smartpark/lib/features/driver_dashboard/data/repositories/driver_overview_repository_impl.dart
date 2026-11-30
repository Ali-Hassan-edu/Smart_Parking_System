import 'package:smartpark/features/driver_dashboard/data/datasources/driver_overview_local_datasource.dart';
import 'package:smartpark/features/driver_dashboard/data/datasources/driver_overview_remote_datasource.dart';
import 'package:smartpark/features/driver_dashboard/domain/entities/driver_overview.dart';
import 'package:smartpark/features/driver_dashboard/domain/repositories/driver_overview_repository.dart';

class DriverOverviewRepositoryImpl implements DriverOverviewRepository {
  const DriverOverviewRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final DriverOverviewRemoteDataSource remote;
  final DriverOverviewLocalDataSource local;

  @override
  Future<DriverOverview> loadOverview(String userId) {
    throw UnimplementedError(
      'DriverOverviewRepository.loadOverview is not implemented in Phase 1.',
    );
  }
}
