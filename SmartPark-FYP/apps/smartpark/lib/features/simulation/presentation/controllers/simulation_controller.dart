import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class SimulationController {
  SimulationController({SimulationEngine? engine})
    : engine = engine ?? SimulationEngine();

  final SimulationEngine engine;

  void start() => engine.start();
  void pause() => engine.pause();
  void resume() => engine.resume();
  void reset() => engine.reset();
  void dispose() => engine.dispose();
}
