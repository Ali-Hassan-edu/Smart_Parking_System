class ParkingBayModel {
  const ParkingBayModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
