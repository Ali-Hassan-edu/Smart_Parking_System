class SimulationConfigModel {
  const SimulationConfigModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
