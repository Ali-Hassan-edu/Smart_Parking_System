import 'package:smartpark/features/reports/domain/entities/report.dart';
import 'package:smartpark/features/reports/domain/repositories/report_repository.dart';

class ListReports {
  const ListReports(this.repository);

  final ReportRepository repository;

  Future<List<Report>> call() {
    throw UnimplementedError('ListReports.call is not implemented in Phase 1.');
  }
}
