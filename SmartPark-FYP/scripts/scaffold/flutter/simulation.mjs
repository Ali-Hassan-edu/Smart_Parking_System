function pending(owner, method) {
  return `throw UnimplementedError('${owner}.${method} is not implemented in Phase 1.');`;
}

function painter(className, shape) {
  const draw = shape === 'circle'
      ? 'canvas.drawCircle(size.center(Offset.zero), size.shortestSide / 3, paint);'
      : shape === 'line'
          ? 'canvas.drawLine(Offset.zero, Offset(size.width, size.height), paint);'
          : 'canvas.drawRRect(RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)), paint);';
  return `import 'package:flutter/material.dart';

class ${className} extends CustomPainter {
  const ${className}({this.color = const Color(0xFF172B3A)});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    ${draw}
  }

  @override
  bool shouldRepaint(covariant ${className} oldDelegate) => oldDelegate.color != color;
}
`;
}

const painters = [
  ['parking_lot_painter.dart', 'ParkingLotPainter', 'rect'],
  ['parking_bay_painter.dart', 'ParkingBayPainter', 'rect'],
  ['road_marking_painter.dart', 'RoadMarkingPainter', 'line'],
  ['virtual_vehicle_painter.dart', 'VirtualVehiclePainter', 'rect'],
  ['car_painter.dart', 'CarPainter', 'rect'],
  ['motorcycle_painter.dart', 'MotorcyclePainter', 'rect'],
  ['gate_painter.dart', 'GatePainter', 'line'],
  ['sensor_painter.dart', 'SensorPainter', 'circle'],
  ['led_indicator_painter.dart', 'LedIndicatorPainter', 'circle'],
  ['guidance_path_painter.dart', 'GuidancePathPainter', 'line'],
];

function widget(className, body) {
  return `import 'package:flutter/material.dart';

class ${className} extends StatelessWidget {
  const ${className}({super.key});

  @override
  Widget build(BuildContext context) {
    ${body}
  }
}
`;
}

export function simulationFiles() {
  const files = {};

  files['features/simulation/domain/engines/simulation_clock.dart'] = `/// Controllable demonstration clock. It does not change the device clock.
class SimulationClock {
  SimulationClock({DateTime? start, this.speed = 1})
      : _current = (start ?? DateTime.now()).toUtc() {
    if (speed <= 0) {
      throw ArgumentError.value(speed, 'speed', 'Speed must be positive.');
    }
  }

  DateTime _current;
  double speed;
  bool _paused = true;

  DateTime get now => _current;
  bool get isPaused => _paused;

  void pause() => _paused = true;

  void resume() => _paused = false;

  void setSpeed(double value) {
    if (value <= 0) {
      throw ArgumentError.value(value, 'speed', 'Speed must be positive.');
    }
    speed = value;
  }

  void advance(Duration elapsed) {
    if (_paused || elapsed <= Duration.zero) {
      return;
    }
    final scaled = (elapsed.inMicroseconds * speed).round();
    _current = _current.add(Duration(microseconds: scaled));
  }

  void jumpTo(DateTime time) {
    _current = time.toUtc();
  }

  void reset({DateTime? start}) {
    _current = (start ?? DateTime.utc(2026, 1, 1)).toUtc();
    _paused = true;
    speed = 1;
  }
}
`;

  files['features/simulation/domain/engines/simulation_engine.dart'] = `import 'package:smartpark/core/config/simulation_config.dart';
import 'package:smartpark/features/simulation/domain/engines/simulation_clock.dart';

/// Owns the simulation clock. It does not move vehicles or authorize gates.
class SimulationEngine {
  SimulationEngine({SimulationClock? clock, SimulationConfig? config})
      : clock = clock ?? SimulationClock(start: DateTime.utc(2026, 1, 1)),
        config = config ?? const SimulationConfig();

  final SimulationClock clock;
  final SimulationConfig config;
  bool _running = false;

  bool get isRunning => _running;

  void start() {
    _running = true;
    clock.resume();
  }

  void pause() {
    _running = false;
    clock.pause();
  }

  void resume() {
    _running = true;
    clock.resume();
  }

  void reset() {
    _running = false;
    clock.reset();
  }

  void dispose() {
    _running = false;
    clock.pause();
  }
}
`;

  const throwingEngines = [
    ['vehicle_movement_engine.dart', 'VehicleMovementEngine', 'moveAlong'],
    ['parking_assignment_engine.dart', 'ParkingAssignmentEngine', 'assign'],
    ['occupancy_detection_engine.dart', 'OccupancyDetectionEngine', 'consider'],
    ['virtual_sensor_engine.dart', 'VirtualSensorEngine', 'sample'],
    ['gate_animation_engine.dart', 'GateAnimationEngine', 'animate'],
    ['route_guidance_engine.dart', 'RouteGuidanceEngine', 'guide'],
    ['led_status_engine.dart', 'LedStatusEngine', 'refresh'],
    ['fault_injection_engine.dart', 'FaultInjectionEngine', 'inject'],
    ['scenario_engine.dart', 'ScenarioEngine', 'run'],
  ];
  for (const [file, className, method] of throwingEngines) {
    files[`features/simulation/domain/engines/${file}`] = `class ${className} {
  const ${className}();

  void ${method}() {
    ${pending(className, method)}
  }
}
`;
  }

  files['features/simulation/domain/events/simulation_event_type.dart'] = `enum SimulationEventType {
  sensorReading,
  sensorHeartbeat,
  vehicleArrival,
  vehicleParking,
  vehicleDeparture,
  gateOpen,
  gateClose,
  connectionLost,
  connectionRestored,
  sensorFault,
}
`;

  files['features/simulation/domain/entities/simulation_event.dart'] = `import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class SimulationEvent {
  const SimulationEvent({
    required this.eventId,
    required this.eventType,
    required this.source,
    required this.facilityId,
    required this.deviceId,
    required this.timestamp,
    required this.sequence,
    this.schemaVersion = 1,
    this.payload = const {},
  });

  final String eventId;
  final SimulationEventType eventType;
  final String source;
  final String facilityId;
  final String deviceId;
  final DateTime timestamp;
  final int sequence;
  final int schemaVersion;
  final Map<String, Object?> payload;
}
`;

  const events = [
    ['sensor_reading_event.dart', 'SensorReadingEvent', 'sensorReading', 'bool', 'occupied'],
    ['sensor_heartbeat_event.dart', 'SensorHeartbeatEvent', 'sensorHeartbeat', '', ''],
    ['vehicle_arrival_event.dart', 'VehicleArrivalEvent', 'vehicleArrival', 'String', 'vehicleId'],
    ['vehicle_parking_event.dart', 'VehicleParkingEvent', 'vehicleParking', 'String', 'bayCode'],
    ['vehicle_departure_event.dart', 'VehicleDepartureEvent', 'vehicleDeparture', 'String', 'bayCode'],
    ['gate_open_event.dart', 'GateOpenEvent', 'gateOpen', 'String', 'direction'],
    ['gate_close_event.dart', 'GateCloseEvent', 'gateClose', 'String', 'direction'],
    ['connection_lost_event.dart', 'ConnectionLostEvent', 'connectionLost', '', ''],
    ['connection_restored_event.dart', 'ConnectionRestoredEvent', 'connectionRestored', '', ''],
    ['sensor_fault_event.dart', 'SensorFaultEvent', 'sensorFault', 'String', 'reason'],
  ];
  for (const [file, className, type, fieldType, fieldName] of events) {
    const extraArg = fieldName ? `\n    required this.${fieldName},` : '';
    const extraField = fieldName ? `\n\n  final ${fieldType} ${fieldName};` : '';
    const payload = fieldName ? `{ '${fieldName}': ${fieldName} }` : 'const {}';
    files[`features/simulation/domain/events/${file}`] = `import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/events/simulation_event_type.dart';

class ${className} extends SimulationEvent {
  ${className}({
    required super.eventId,
    required super.source,
    required super.facilityId,
    required super.deviceId,
    required super.timestamp,
    required super.sequence,${extraArg}
  }) : super(
          eventType: SimulationEventType.${type},
          payload: ${payload},
        );${extraField}
}
`;
  }

  files['features/simulation/domain/entities/parking_bay.dart'] = `import 'package:smartpark/core/enums/slot_type.dart';

class ParkingBay {
  const ParkingBay({
    required this.id,
    required this.code,
    required this.type,
    required this.x,
    required this.y,
  });

  final String id;
  final String code;
  final SlotType type;
  final double x;
  final double y;
}
`;

  files['features/simulation/domain/entities/parking_layout.dart'] = `import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/simulation/domain/entities/parking_bay.dart';

class ParkingLayout {
  const ParkingLayout({
    required this.id,
    required this.facilityId,
    required this.name,
    required this.bays,
  });

  static const demonstration = ParkingLayout(
    id: 'layout-demo',
    facilityId: 'demo-facility',
    name: 'Demonstration lot',
    bays: [
      ParkingBay(id: 'bay-a01', code: 'A-01', type: SlotType.car, x: 32, y: 24),
      ParkingBay(id: 'bay-a02', code: 'A-02', type: SlotType.car, x: 112, y: 24),
      ParkingBay(id: 'bay-a03', code: 'A-03', type: SlotType.car, x: 192, y: 24),
      ParkingBay(id: 'bay-a04', code: 'A-04', type: SlotType.car, x: 272, y: 24),
      ParkingBay(id: 'bay-b01', code: 'B-01', type: SlotType.motorcycle, x: 32, y: 140),
      ParkingBay(id: 'bay-b02', code: 'B-02', type: SlotType.motorcycle, x: 112, y: 140),
    ],
  );

  final String id;
  final String facilityId;
  final String name;
  final List<ParkingBay> bays;
}
`;

  const simpleEntities = [
    ['simulation_state.dart', 'SimulationState', `required this.mode,\n    required this.isConnected,`, `import 'package:smartpark/core/enums/simulation_mode.dart';\n`, `final SimulationMode mode;\n  final bool isConnected;`],
    ['simulation_scenario.dart', 'SimulationScenario', `required this.id,\n    required this.name,\n    required this.description,`, '', `final String id;\n  final String name;\n  final String description;`],
    ['virtual_vehicle.dart', 'VirtualVehicle', `required this.id,\n    required this.type,\n    required this.x,\n    required this.y,`, `import 'package:smartpark/core/enums/vehicle_type.dart';\n`, `final String id;\n  final VehicleType type;\n  final double x;\n  final double y;`],
    ['virtual_sensor.dart', 'VirtualSensor', `required this.id,\n    required this.bayCode,\n    required this.health,\n    required this.occupied,`, `import 'package:smartpark/core/enums/sensor_health_status.dart';\n`, `final String id;\n  final String bayCode;\n  final SensorHealthStatus health;\n  final bool occupied;`],
    ['virtual_gate.dart', 'VirtualGate', `required this.id,\n    required this.direction,\n    required this.status,`, `import 'package:smartpark/core/enums/gate_status.dart';\n`, `final String id;\n  final String direction;\n  final GateStatus status;`],
    ['virtual_led.dart', 'VirtualLed', `required this.id,\n    required this.bayCode,\n    required this.lit,`, '', `final String id;\n  final String bayCode;\n  final bool lit;`],
    ['route_path.dart', 'RoutePath', `required this.id,\n    required this.fromBay,\n    required this.toBay,`, '', `final String id;\n  final String fromBay;\n  final String toBay;`],
    ['queued_event.dart', 'QueuedEvent', `required this.eventId,\n    required this.sequence,\n    required this.timestamp,`, '', `final String eventId;\n  final int sequence;\n  final DateTime timestamp;`],
  ];
  for (const [file, className, params, imports, fields] of simpleEntities) {
    files[`features/simulation/domain/entities/${file}`] = `${imports}class ${className} {
  const ${className}({
    ${params}
  });

  ${fields}
}
`;
  }

  const modelNames = [
    'simulation_event', 'simulation_state', 'simulation_config', 'simulation_scenario',
    'virtual_vehicle', 'virtual_sensor', 'virtual_gate', 'virtual_led',
    'parking_layout', 'parking_bay', 'route_path', 'queued_event',
  ];
  for (const name of modelNames) {
    const className = name.split('_').map((part) => part[0].toUpperCase() + part.slice(1)).join('') + 'Model';
    files[`features/simulation/data/models/${name}_model.dart`] = `class ${className} {
  const ${className}({required this.id});

  final String id;

  Map<String, dynamic> toJson() => {'id': id};
}
`;
  }

  files['features/simulation/domain/repositories/simulation_repository.dart'] = `import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';

abstract interface class SimulationRepository {
  Future<void> publish(SimulationEvent event);
  Future<List<SimulationEvent>> recent(String facilityId);
}
`;

  files['features/simulation/data/datasources/simulation_remote_datasource.dart'] = `import 'package:smartpark/core/network/api_client.dart';

class SimulationRemoteDataSource {
  const SimulationRemoteDataSource(this.client);

  final ApiClient client;

  Future<void> publish(Map<String, dynamic> event) {
    ${pending('SimulationRemoteDataSource', 'publish').replace('throw', 'throw ')}
  }
}
`;

  // The replace above is sloppy if pending already includes throw. Let me not do that.
  // I'll overwrite the remote datasource below after the loop... actually I'll fix by rewriting the key.

  files['features/simulation/data/datasources/simulation_remote_datasource.dart'] = `import 'package:smartpark/core/network/api_client.dart';

class SimulationRemoteDataSource {
  const SimulationRemoteDataSource(this.client);

  final ApiClient client;

  Future<void> publish(Map<String, dynamic> event) {
    throw UnimplementedError(
      'SimulationRemoteDataSource.publish is not implemented in Phase 1.',
    );
  }
}
`;

  files['features/simulation/data/datasources/simulation_local_datasource.dart'] = `class SimulationLocalDataSource {
  const SimulationLocalDataSource();

  Future<void> save(Map<String, dynamic> event) {
    throw UnimplementedError(
      'Local simulation storage is not implemented in Phase 1.',
    );
  }
}
`;

  files['features/simulation/data/datasources/simulation_mock_datasource.dart'] = `class SimulationMockDataSource {
  const SimulationMockDataSource();

  List<String> demonstrationBayCodes() => const ['A-01', 'A-02', 'A-03', 'A-04', 'B-01', 'B-02'];
}
`;

  files['features/simulation/data/repositories/simulation_repository_impl.dart'] = `import 'package:smartpark/features/simulation/data/datasources/simulation_local_datasource.dart';
import 'package:smartpark/features/simulation/data/datasources/simulation_remote_datasource.dart';
import 'package:smartpark/features/simulation/domain/entities/simulation_event.dart';
import 'package:smartpark/features/simulation/domain/repositories/simulation_repository.dart';

class SimulationRepositoryImpl implements SimulationRepository {
  const SimulationRepositoryImpl({required this.remote, required this.local});

  final SimulationRemoteDataSource remote;
  final SimulationLocalDataSource local;

  @override
  Future<void> publish(SimulationEvent event) {
    throw UnimplementedError(
      'SimulationRepository.publish is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<SimulationEvent>> recent(String facilityId) {
    throw UnimplementedError(
      'Recent simulation events are not implemented in Phase 1.',
    );
  }
}
`;

  const services = [
    ['simulation_event_dispatcher.dart', 'SimulationEventDispatcher', 'dispatch'],
    ['event_queue_service.dart', 'EventQueueService', 'enqueue'],
    ['event_replay_service.dart', 'EventReplayService', 'replay'],
    ['simulation_sync_service.dart', 'SimulationSyncService', 'synchronize'],
    ['simulation_scheduler.dart', 'SimulationScheduler', 'schedule'],
    ['virtual_device_registry.dart', 'VirtualDeviceRegistry', 'register'],
    ['simulation_connectivity_service.dart', 'SimulationConnectivityService', 'status'],
  ];
  for (const [file, className, method] of services) {
    files[`features/simulation/domain/services/${file}`] = `class ${className} {
  const ${className}();

  void ${method}() {
    ${pending(className, method)}
  }
}
`;
  }

  const scenarios = [
    ['normal_parking_scenario.dart', 'NormalParkingScenario', 'normal-parking', 'A reserved vehicle arrives, parks, and leaves.'],
    ['vehicle_entry_scenario.dart', 'VehicleEntryScenario', 'vehicle-entry', 'A vehicle is authorized at the entry gate.'],
    ['vehicle_exit_scenario.dart', 'VehicleExitScenario', 'vehicle-exit', 'A vehicle is authorized at the exit gate.'],
    ['walk_in_scenario.dart', 'WalkInScenario', 'walk-in', 'An operator registers a vehicle without a reservation.'],
    ['full_capacity_scenario.dart', 'FullCapacityScenario', 'full-capacity', 'Every bay is occupied.'],
    ['booking_conflict_scenario.dart', 'BookingConflictScenario', 'booking-conflict', 'Two reservations overlap on one bay.'],
    ['no_show_scenario.dart', 'NoShowScenario', 'no-show', 'A reservation passes the arrival hold.'],
    ['overstay_scenario.dart', 'OverstayScenario', 'overstay', 'A session remains active after the booked end.'],
    ['invalid_ticket_scenario.dart', 'InvalidTicketScenario', 'invalid-ticket', 'A gate rejects an unknown ticket.'],
    ['false_reading_scenario.dart', 'FalseReadingScenario', 'false-reading', 'A single contradictory reading is ignored.'],
    ['noisy_sensor_scenario.dart', 'NoisySensorScenario', 'noisy-sensor', 'Readings alternate before confirmation.'],
    ['offline_sensor_scenario.dart', 'OfflineSensorScenario', 'offline-sensor', 'A sensor stops reporting.'],
    ['stuck_sensor_scenario.dart', 'StuckSensorScenario', 'stuck-sensor', 'A sensor repeats one value.'],
    ['delayed_heartbeat_scenario.dart', 'DelayedHeartbeatScenario', 'delayed-heartbeat', 'Heartbeats arrive late.'],
    ['offline_connection_scenario.dart', 'OfflineConnectionScenario', 'offline-connection', 'The simulator loses connectivity.'],
    ['event_replay_scenario.dart', 'EventReplayScenario', 'event-replay', 'Queued events are replayed in order.'],
    ['duplicate_event_scenario.dart', 'DuplicateEventScenario', 'duplicate-event', 'A repeated event id is ignored.'],
    ['payment_failure_scenario.dart', 'PaymentFailureScenario', 'payment-failure', 'A simulated wallet payment fails.'],
  ];
  for (const [file, className, id, description] of scenarios) {
    files[`features/simulation/domain/scenarios/${file}`] = `import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ${className} {
  const ${className}();

  String get id => '${id}';
  String get description => '${description}';

  Future<void> run(SimulationEngine engine) {
    throw UnimplementedError(
      '${className} is not implemented in Phase 1.',
    );
  }
}
`;
  }

  const usecases = [
    'StartSimulation', 'PauseSimulation', 'ResumeSimulation', 'ResetSimulation',
    'AddVirtualVehicle', 'SimulateVehicleArrival', 'SimulateVehicleParking',
    'SimulateVehicleDeparture', 'GenerateSensorReading', 'InjectSensorFault',
    'StopSensorHeartbeat', 'RecalibrateSensor', 'DisconnectSimulator',
    'ReconnectSimulator', 'ReplayQueuedEvents',
  ];
  for (const className of usecases) {
    const file = className.replace(/([a-z0-9])([A-Z])/g, '$1_$2').toLowerCase();
    files[`features/simulation/domain/usecases/${file}.dart`] = `import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class ${className} {
  const ${className}(this.engine);

  final SimulationEngine engine;

  Future<void> call() {
    throw UnimplementedError(
      '${className} is not implemented in Phase 1.',
    );
  }
}
`;
  }

  for (const [file, className, shape] of painters) {
    files[`features/simulation/presentation/painters/${file}`] = painter(className, shape);
  }

  files['features/simulation/presentation/controllers/simulation_controller.dart'] = `import 'package:smartpark/features/simulation/domain/engines/simulation_engine.dart';

class SimulationController {
  SimulationController({SimulationEngine? engine}) : engine = engine ?? SimulationEngine();

  final SimulationEngine engine;

  void start() => engine.start();
  void pause() => engine.pause();
  void resume() => engine.resume();
  void reset() => engine.reset();
  void dispose() => engine.dispose();
}
`;

  files['features/simulation/presentation/controllers/vehicle_animation_controller.dart'] = `import 'package:flutter/widgets.dart';

/// Owns a ticker. The State that creates this controller must dispose it.
class VehicleAnimationController {
  VehicleAnimationController(TickerProvider vsync)
      : controller = AnimationController(
          vsync: vsync,
          duration: const Duration(milliseconds: 800),
        );

  final AnimationController controller;

  void dispose() => controller.dispose();
}
`;

  files['features/simulation/presentation/controllers/gate_animation_controller.dart'] = `import 'package:flutter/widgets.dart';

/// Visual gate motion only. Authorization stays on the backend.
class GateAnimationController {
  GateAnimationController(TickerProvider vsync)
      : controller = AnimationController(
          vsync: vsync,
          duration: const Duration(milliseconds: 600),
        );

  final AnimationController controller;

  void dispose() => controller.dispose();
}
`;

  files['features/simulation/presentation/controllers/canvas_controller.dart'] = `import 'package:flutter/widgets.dart';

class CanvasController {
  Matrix4 transform = Matrix4.identity();

  void reset() {
    transform = Matrix4.identity();
  }
}
`;

  files['features/simulation/presentation/controllers/scenario_controller.dart'] = `class ScenarioController {
  String? selectedId;

  void select(String id) {
    selectedId = id;
  }

  void clear() {
    selectedId = null;
  }
}
`;

  files['features/simulation/presentation/states/simulation_view_state.dart'] = `import 'package:smartpark/core/enums/simulation_mode.dart';

class SimulationViewState {
  const SimulationViewState({this.mode = SimulationMode.idle, this.message});

  const SimulationViewState.initial() : this();

  final SimulationMode mode;
  final String? message;
}
`;

  files['features/simulation/presentation/states/vehicle_animation_state.dart'] = `class VehicleAnimationState {
  const VehicleAnimationState({this.progress = 0});

  final double progress;
}
`;

  files['features/simulation/presentation/states/sensor_view_state.dart'] = `import 'package:smartpark/core/enums/sensor_health_status.dart';

class SensorViewState {
  const SensorViewState({this.health = SensorHealthStatus.healthy});

  final SensorHealthStatus health;
}
`;

  files['features/simulation/presentation/states/synchronization_state.dart'] = `class SynchronizationState {
  const SynchronizationState({this.pendingCount = 0, this.isSynchronizing = false});

  final int pendingCount;
  final bool isSynchronizing;
}
`;

  const providers = [
    ['simulation_provider.dart', 'SimulationViewState', 'simulationView', 'simulation_view_state.dart'],
    ['simulation_clock_provider.dart', 'DateTime', 'simulationNow', ''],
    ['virtual_vehicle_provider.dart', 'int', 'virtualVehicleCount', ''],
    ['virtual_sensor_provider.dart', 'int', 'virtualSensorCount', ''],
    ['virtual_gate_provider.dart', 'int', 'virtualGateCount', ''],
    ['simulation_event_provider.dart', 'int', 'simulationEventCount', ''],
    ['offline_queue_provider.dart', 'int', 'offlineQueueCount', ''],
  ];
  for (const [file, type, name] of providers) {
    const initial = type === 'SimulationViewState'
        ? 'const SimulationViewState.initial()'
        : type === 'DateTime'
            ? 'DateTime.utc(2026, 1, 1)'
            : '0';
    const importLine = type === 'SimulationViewState'
        ? "import 'package:smartpark/features/simulation/presentation/states/simulation_view_state.dart';\n"
        : '';
    files[`features/simulation/presentation/providers/${file}`] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
${importLine}
final ${name}Provider = Provider<${type}>((ref) => ${initial});
`;
  }

  files['features/simulation/presentation/providers/simulation_config_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/config/simulation_config.dart';

final simulationConfigProvider = Provider<SimulationConfig>(
  (ref) => const SimulationConfig(),
);
`;

  files['features/simulation/presentation/providers/parking_layout_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/features/simulation/domain/entities/parking_layout.dart';

final parkingLayoutProvider = Provider<ParkingLayout>(
  (ref) => ParkingLayout.demonstration,
);
`;

  files['features/simulation/presentation/providers/scenario_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';

final selectedScenarioProvider = Provider<String?>((ref) => null);
`;

  const widgets = [
    ['simulation_canvas.dart', 'SimulationCanvas', 'InteractiveViewer'],
    ['virtual_parking_map.dart', 'VirtualParkingMap', 'map'],
    ['parking_bay_widget.dart', 'ParkingBayWidget', 'bay'],
    ['virtual_vehicle_widget.dart', 'VirtualVehicleWidget', 'vehicle'],
    ['virtual_car_widget.dart', 'VirtualCarWidget', 'car'],
    ['virtual_motorcycle_widget.dart', 'VirtualMotorcycleWidget', 'motorcycle'],
    ['virtual_gate_widget.dart', 'VirtualGateWidget', 'gate'],
    ['virtual_sensor_widget.dart', 'VirtualSensorWidget', 'sensor'],
    ['virtual_led_widget.dart', 'VirtualLedWidget', 'led'],
    ['digital_availability_display.dart', 'DigitalAvailabilityDisplay', 'availability'],
    ['guidance_route_widget.dart', 'GuidanceRouteWidget', 'guidance'],
    ['simulation_toolbar.dart', 'SimulationToolbar', 'toolbar'],
    ['simulation_control_panel.dart', 'SimulationControlPanel', 'controls'],
    ['vehicle_control_panel.dart', 'VehicleControlPanel', 'vehicles'],
    ['sensor_control_panel.dart', 'SensorControlPanel', 'sensors'],
    ['gate_control_panel.dart', 'GateControlPanel', 'gates'],
    ['connection_control_panel.dart', 'ConnectionControlPanel', 'connection'],
    ['simulation_speed_selector.dart', 'SimulationSpeedSelector', 'speed'],
    ['scenario_selector.dart', 'ScenarioSelector', 'scenarios'],
    ['simulation_kpi_cards.dart', 'SimulationKpiCards', 'kpi'],
    ['sensor_reading_counter.dart', 'SensorReadingCounter', 'readings'],
    ['event_log_panel.dart', 'EventLogPanel', 'events'],
    ['event_log_row.dart', 'EventLogRow', 'event'],
    ['offline_queue_panel.dart', 'OfflineQueuePanel', 'queue'],
    ['simulation_clock_widget.dart', 'SimulationClockWidget', 'clock'],
    ['simulation_status_legend.dart', 'SimulationStatusLegend', 'legend'],
  ];
  for (const [file, className, label] of widgets) {
    const paintImport = className === 'SimulationCanvas'
        ? "import 'package:smartpark/features/simulation/presentation/painters/parking_lot_painter.dart';\n"
        : '';
    const body = className === 'SimulationCanvas'
        ? `return InteractiveViewer(
      child: const CustomPaint(
        painter: ParkingLotPainter(),
        child: SizedBox(width: 360, height: 220),
      ),
    );`
        : `return Text('${label} placeholder');`;
    files[`features/simulation/presentation/widgets/${file}`] = `import 'package:flutter/material.dart';
${paintImport}class ${className} extends StatelessWidget {
  const ${className}({this.label = '${label}', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    ${body}
  }
}
`;
  }

  return files;
}
