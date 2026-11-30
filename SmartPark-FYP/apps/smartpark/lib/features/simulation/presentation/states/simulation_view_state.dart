import 'package:smartpark/core/enums/simulation_mode.dart';

class SimulationViewState {
  const SimulationViewState({this.mode = SimulationMode.idle, this.message});

  const SimulationViewState.initial() : this();

  final SimulationMode mode;
  final String? message;
}
