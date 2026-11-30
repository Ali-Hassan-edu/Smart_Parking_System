import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/simulation/domain/entities/parking_bay.dart';

class ParkingLayout {
  const ParkingLayout({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.bays,
  });

  static const demonstration = ParkingLayout(
    id: 'layout-demo',
    facilityId: 'demo-facility',
    name: 'Demonstration lot',
    bays: [
      ParkingBay(id: 'bay-a01', code: 'A-01', type: SlotType.car, x: 32, y: 24),
      ParkingBay(
        id: 'bay-a02',
        code: 'A-02',
        type: SlotType.car,
        x: 112,
        y: 24,
      ),
      ParkingBay(
        id: 'bay-a03',
        code: 'A-03',
        type: SlotType.car,
        x: 192,
        y: 24,
      ),
      ParkingBay(
        id: 'bay-a04',
        code: 'A-04',
        type: SlotType.car,
        x: 272,
        y: 24,
      ),
      ParkingBay(
        id: 'bay-b01',
        code: 'B-01',
        type: SlotType.motorcycle,
        x: 32,
        y: 140,
      ),
      ParkingBay(
        id: 'bay-b02',
        code: 'B-02',
        type: SlotType.motorcycle,
        x: 112,
        y: 140,
      ),
    ],
  );

  final String id;
  final String facilityId;
  final String name;
  final List<ParkingBay> bays;
}
