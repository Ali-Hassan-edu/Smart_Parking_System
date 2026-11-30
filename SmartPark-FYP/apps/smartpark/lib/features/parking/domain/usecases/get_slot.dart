import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/domain/repositories/parking_slot_repository.dart';

class GetSlot {
  const GetSlot(this.repository);

  final ParkingSlotRepository repository;

  Future<ParkingSlot> call(String slotId) {
    return repository.getSlot(slotId);
  }
}
