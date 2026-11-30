class SimulationEventModel {
  const SimulationEventModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
