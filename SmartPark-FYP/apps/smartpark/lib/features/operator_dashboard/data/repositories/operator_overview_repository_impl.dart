import 'package:smartpark/features/operator_dashboard/data/datasources/operator_overview_local_datasource.dart';
import 'package:smartpark/features/operator_dashboard/data/datasources/operator_overview_remote_datasource.dart';
import 'package:smartpark/features/operator_dashboard/domain/entities/operator_overview.dart';
import 'package:smartpark/features/operator_dashboard/domain/repositories/operator_overview_repository.dart';

class OperatorOverviewRepositoryImpl implements OperatorOverviewRepository {
  const OperatorOverviewRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final OperatorOverviewRemoteDataSource remote;
  final OperatorOverviewLocalDataSource local;

  @override
  Future<OperatorOverview> loadOverview(String facilityId) {
    throw UnimplementedError(
      'OperatorOverviewRepository.loadOverview is not implemented in Phase 1.',
    );
  }
}
