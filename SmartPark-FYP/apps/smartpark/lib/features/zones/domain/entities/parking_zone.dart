class ParkingZone {
  const ParkingZone({
    required this.id,
    required this.facilityId,
    required this.floorId,
    required this.name,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String floorId;
  final String name;
  final DateTime createdAt;
  final DateTime updatedAt;
}
