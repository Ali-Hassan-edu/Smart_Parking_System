import 'package:smartpark/features/guidance/data/datasources/guidance_instruction_local_datasource.dart';
import 'package:smartpark/features/guidance/data/datasources/guidance_instruction_remote_datasource.dart';
import 'package:smartpark/features/guidance/domain/entities/guidance_instruction.dart';
import 'package:smartpark/features/guidance/domain/repositories/guidance_instruction_repository.dart';

class GuidanceInstructionRepositoryImpl
    implements GuidanceInstructionRepository {
  const GuidanceInstructionRepositoryImpl({
    required this.remote,
    required this.local,
  });

  final GuidanceInstructionRemoteDataSource remote;
  final GuidanceInstructionLocalDataSource local;

  @override
  Future<GuidanceInstruction> getGuidance(String bookingId) {
    throw UnimplementedError(
      'GuidanceInstructionRepository.getGuidance is not implemented in Phase 1.',
    );
  }
}
