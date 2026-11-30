class VirtualSensorModel {
  const VirtualSensorModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
