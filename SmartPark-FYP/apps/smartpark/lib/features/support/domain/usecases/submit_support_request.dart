import 'package:smartpark/features/support/domain/entities/support_request.dart';
import 'package:smartpark/features/support/domain/repositories/support_request_repository.dart';

class SubmitSupportRequest {
  const SubmitSupportRequest(this.repository);

  final SupportRequestRepository repository;

  Future<SupportRequest> call(SupportRequest request) {
    throw UnimplementedError(
      'SubmitSupportRequest.call is not implemented in Phase 1.',
    );
  }
}
