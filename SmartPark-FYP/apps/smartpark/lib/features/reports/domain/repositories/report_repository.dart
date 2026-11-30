import 'package:smartpark/features/reports/domain/entities/report.dart';

abstract interface class ReportRepository {
  Future<List<Report>> listReports();
}
