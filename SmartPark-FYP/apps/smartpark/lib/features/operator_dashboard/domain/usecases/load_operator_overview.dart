import 'package:smartpark/features/operator_dashboard/domain/entities/operator_overview.dart';
import 'package:smartpark/features/operator_dashboard/domain/repositories/operator_overview_repository.dart';

class LoadOperatorOverview {
  const LoadOperatorOverview(this.repository);

  final OperatorOverviewRepository repository;

  Future<OperatorOverview> call(String facilityId) {
    throw UnimplementedError(
      'LoadOperatorOverview.call is not implemented in Phase 1.',
    );
  }
}
