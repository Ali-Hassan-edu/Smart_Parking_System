import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/domain/repositories/parking_slot_repository.dart';

class ListSlots {
  const ListSlots(this.repository);

  final ParkingSlotRepository repository;

  Future<List<ParkingSlot>> call(String facilityId) {
    return repository.listSlots(facilityId);
  }
}
