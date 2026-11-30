import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';

abstract interface class ParkingSlotRepository {
  Future<List<ParkingSlot>> listSlots(String facilityId);
  Future<ParkingSlot> getSlot(String slotId);
  Future<ParkingSlot> updateOperational(String slotId, String availability);
}
