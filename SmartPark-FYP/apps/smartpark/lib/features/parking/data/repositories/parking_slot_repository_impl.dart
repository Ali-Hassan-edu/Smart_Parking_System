import 'package:smartpark/features/parking/data/datasources/parking_slot_local_datasource.dart';
import 'package:smartpark/features/parking/data/datasources/parking_slot_remote_datasource.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/domain/repositories/parking_slot_repository.dart';

class ParkingSlotRepositoryImpl implements ParkingSlotRepository {
  const ParkingSlotRepositoryImpl({required this.remote, required this.local});

  final ParkingSlotRemoteDataSource remote;
  final ParkingSlotLocalDataSource local;

  @override
  Future<List<ParkingSlot>> listSlots(String facilityId) async {
    final slots = await remote.fetchForFacility(facilityId);
    return slots.map((item) => item.toEntity()).toList();
  }

  @override
  Future<ParkingSlot> getSlot(String slotId) async {
    return (await remote.fetchOne(slotId)).toEntity();
  }

  @override
  Future<ParkingSlot> updateOperational(
    String slotId,
    String availability,
  ) async {
    return (await remote.updateOperational(slotId, availability)).toEntity();
  }
}
