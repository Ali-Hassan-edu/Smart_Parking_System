import 'package:smartpark/features/support/domain/entities/support_request.dart';

abstract interface class SupportRequestRepository {
  Future<SupportRequest> submitRequest(SupportRequest request);
}
