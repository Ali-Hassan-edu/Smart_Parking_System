class ParkingFloor {
  const ParkingFloor({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.level,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String facilityId;
  final String name;
  final int level;
  final DateTime createdAt;
  final DateTime updatedAt;
}
