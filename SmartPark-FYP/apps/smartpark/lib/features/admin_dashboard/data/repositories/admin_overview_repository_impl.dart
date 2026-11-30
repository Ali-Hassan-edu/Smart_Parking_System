import 'package:smartpark/features/admin_dashboard/data/datasources/admin_overview_local_datasource.dart';
import 'package:smartpark/features/admin_dashboard/data/datasources/admin_overview_remote_datasource.dart';
import 'package:smartpark/features/admin_dashboard/domain/entities/admin_overview.dart';
import 'package:smartpark/features/admin_dashboard/domain/repositories/admin_overview_repository.dart';

class AdminOverviewRepositoryImpl implements AdminOverviewRepository {
  const AdminOverviewRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final AdminOverviewRemoteDataSource remote;
  final AdminOverviewLocalDataSource local;

  @override
  Future<AdminOverview> loadOverview(String facilityId) {
    throw UnimplementedError(
      'AdminOverviewRepository.loadOverview is not implemented in Phase 1.',
    );
  }
}
