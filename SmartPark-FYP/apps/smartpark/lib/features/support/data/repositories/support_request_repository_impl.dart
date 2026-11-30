import 'package:smartpark/features/support/data/datasources/support_request_local_datasource.dart';
import 'package:smartpark/features/support/data/datasources/support_request_remote_datasource.dart';
import 'package:smartpark/features/support/domain/entities/support_request.dart';
import 'package:smartpark/features/support/domain/repositories/support_request_repository.dart';

class SupportRequestRepositoryImpl implements SupportRequestRepository {
  const SupportRequestRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final SupportRequestRemoteDataSource remote;
  final SupportRequestLocalDataSource local;

  @override
  Future<SupportRequest> submitRequest(SupportRequest request) {
    throw UnimplementedError(
      'SupportRequestRepository.submitRequest is not implemented in Phase 1.',
    );
  }
}
