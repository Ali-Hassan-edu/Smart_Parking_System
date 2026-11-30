import 'package:smartpark/core/utils/json.dart';
import 'package:smartpark/features/guidance/domain/entities/guidance_instruction.dart';

class GuidanceInstructionModel {
  const GuidanceInstructionModel({
    required this.bookingId,
    required this.slotCode,
    required this.message,
  });

  final String bookingId;
  final String slotCode;
  final String message;

  factory GuidanceInstructionModel.fromJson(Map<String, dynamic> json) {
    return GuidanceInstructionModel(
      bookingId: Json.string(json, 'bookingId'),
      slotCode: Json.string(json, 'slotCode'),
      message: Json.string(json, 'message'),
    );
  }

  Map<String, dynamic> toJson() => {
    'bookingId': bookingId,
    'slotCode': slotCode,
    'message': message,
  };

  GuidanceInstruction toEntity() {
    return GuidanceInstruction(
      bookingId: bookingId,
      slotCode: slotCode,
      message: message,
    );
  }
}
