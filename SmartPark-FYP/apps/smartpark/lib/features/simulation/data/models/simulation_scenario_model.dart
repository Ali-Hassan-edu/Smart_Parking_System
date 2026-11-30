class SimulationScenarioModel {
  const SimulationScenarioModel({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
