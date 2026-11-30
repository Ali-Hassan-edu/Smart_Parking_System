import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/reports/data/models/report_model.dart';

class ReportRemoteDataSource {
  const ReportRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<ReportModel>> fetchAll() {
    throw UnimplementedError(
      'ReportRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
