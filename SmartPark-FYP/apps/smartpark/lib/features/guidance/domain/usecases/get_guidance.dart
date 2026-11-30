import 'package:smartpark/features/guidance/domain/entities/guidance_instruction.dart';
import 'package:smartpark/features/guidance/domain/repositories/guidance_instruction_repository.dart';

class GetGuidance {
  const GetGuidance(this.repository);

  final GuidanceInstructionRepository repository;

  Future<GuidanceInstruction> call(String bookingId) {
    throw UnimplementedError('GetGuidance.call is not implemented in Phase 1.');
  }
}
