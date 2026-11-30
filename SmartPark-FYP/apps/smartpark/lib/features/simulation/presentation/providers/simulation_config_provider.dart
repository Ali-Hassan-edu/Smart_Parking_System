import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/config/simulation_config.dart';

final simulationConfigProvider = Provider<SimulationConfig>(
  (ref) => const SimulationConfig(),
);
