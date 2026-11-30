import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/features/simulation/presentation/states/simulation_view_state.dart';

final simulationViewProvider = Provider<SimulationViewState>(
  (ref) => const SimulationViewState.initial(),
);
