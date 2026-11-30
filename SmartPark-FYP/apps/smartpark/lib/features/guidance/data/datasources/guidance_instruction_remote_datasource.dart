import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/guidance/data/models/guidance_instruction_model.dart';

class GuidanceInstructionRemoteDataSource {
  const GuidanceInstructionRemoteDataSource(this.client);

  final ApiClient client;

  Future<List<GuidanceInstructionModel>> fetchAll() {
    throw UnimplementedError(
      'GuidanceInstructionRemoteDataSource.fetchAll is not implemented in Phase 1.',
    );
  }
}
