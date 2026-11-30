import 'package:smartpark/features/guidance/domain/entities/guidance_instruction.dart';

abstract interface class GuidanceInstructionRepository {
  Future<GuidanceInstruction> getGuidance(String bookingId);
}
