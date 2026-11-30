import 'package:smartpark/features/reports/data/datasources/report_local_datasource.dart';
import 'package:smartpark/features/reports/data/datasources/report_remote_datasource.dart';
import 'package:smartpark/features/reports/domain/entities/report.dart';
import 'package:smartpark/features/reports/domain/repositories/report_repository.dart';

class ReportRepositoryImpl implements ReportRepository {
  const ReportRepositoryImpl({required this.remote, required this.local});

  final ReportRemoteDataSource remote;
  final ReportLocalDataSource local;

  @override
  Future<List<Report>> listReports() {
    throw UnimplementedError(
      'ReportRepository.listReports is not implemented in Phase 1.',
    );
  }
}
