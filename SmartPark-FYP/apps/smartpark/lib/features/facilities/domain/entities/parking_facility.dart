class ParkingFacility {
  const ParkingFacility({
    required this.id,
    required this.name,
    required this.address,
    required this.totalSlots,
    required this.isActive,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String name;
  final String address;
  final int totalSlots;
  final bool isActive;
  final DateTime createdAt;
  final DateTime updatedAt;
}
