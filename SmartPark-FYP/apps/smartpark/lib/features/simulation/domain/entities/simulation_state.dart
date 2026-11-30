import 'package:smartpark/core/enums/simulation_mode.dart';

class SimulationState {
  const SimulationState({required this.mode, required this.isConnected});

  final SimulationMode mode;
  final bool isConnected;
}
