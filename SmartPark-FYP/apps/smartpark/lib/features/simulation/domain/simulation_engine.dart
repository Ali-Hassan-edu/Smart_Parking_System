import 'dart:math' as math;

import 'package:flutter/material.dart';

enum SimMotion {
  scheduled,
  incoming,
  queued,
  verifying,
  authorized,
  rejected,
  entering,
  moving,
  parking,
  parked,
  exiting,
  completed,
}

enum GatePhase { closed, opening, open, closing }

enum SimSensor { empty, vehicleDetected, occupied, sensorError }

enum SimLogKind { movement, control, confirmed, attention }

typedef SimLogEntry = ({
  int id,
  Duration elapsed,
  String message,
  SimLogKind kind,
});

class BayOffer {
  const BayOffer({
    required this.code,
    required this.stored,
    required this.bike,
    required this.reserved,
    required this.occupied,
    required this.maintenance,
  });

  final String code;
  final Rect stored;
  final bool bike;
  final bool reserved;
  final bool occupied;
  final bool maintenance;

  bool get selectable => !reserved && !occupied && !maintenance;
}

class SimVehicle {
  SimVehicle({
    required this.id,
    required this.plate,
    required this.driverId,
    required this.bookingId,
    required this.bike,
    required this.tokenValid,
    required this.queueIndex,
    required this.position,
    required this.order,
  });

  final String id;
  final String plate;
  final String driverId;
  final String? bookingId;
  final bool bike;
  bool tokenValid;
  bool serverAccepted = false;
  bool parkRecorded = false;
  bool exitRecorded = false;

  /// True once a leaving vehicle has backed out of its bay. The bay sensor then reads empty.
  bool bayCleared = false;
  String? sessionId;
  String? slotCode;
  SimMotion motion = SimMotion.queued;
  String? rejectReason;
  Offset position;
  double angle = 0;
  double verifyLeft = 0;
  int queueIndex;
  int order;
  bool leaving = false;

  /// Out of view: a turned-away vehicle that drove off, or one that left through the exit.
  bool offstage = false;

  /// A turned-away vehicle that was later accepted comes back to the end of the queue.
  bool requeue = false;

  /// True while the vehicle wants to move but must wait for another vehicle, a gate or a junction.
  bool blocked = false;
  double travelled = 0;

  List<Offset> route = const [];
  int leg = 0;

  /// The first [reverseLegs] legs of [route] are driven in reverse (backing out of a bay).
  int reverseLegs = 0;

  double get length => bike ? 16 : 22;
  double get breadth => bike ? 8 : 10;
}

class _Zone {
  const _Zone(this.id, this.center, this.radius);

  final String id;
  final Offset center;
  final double radius;

  bool contains(Offset point) => (point - center).distance < radius;
}

/// Top-down yard. Vehicles drive a one-way loop: in through the entry gate on the left,
/// along the main lane or the north and south aisles, and out through the exit gate on the
/// right. Moving vehicles keep a following distance, take turns at the east merge and at
/// bay mouths, and never cross a closed gate. The engine only moves vehicles; the operator
/// yard records server state for the vehicles that carry a real booking.
class SimulationEngine {
  static const apron = 240.0;
  static const width = 1240.0;
  static const height = 420.0;
  static const laneY = 210.0;
  static const northY = 100.0;
  static const southY = 320.0;
  static const westX = 264.0;
  static const eastX = 1200.0;
  static const entryGateX = 246.0;
  static const exitGateX = 1222.0;
  static const turnAwayX = 222.0;
  static const outX = 1290.0;
  static const cruise = 110.0;
  static const queueGap = 28.0;
  static const entry = Offset(westX, laneY);
  static const exit = Offset(exitGateX, laneY);
  static const _gateTime = 0.45;

  final List<SimVehicle> vehicles = [];
  final List<SimLogEntry> timeline = [];
  List<String> get log => [for (final entry in timeline) entry.message];
  final Map<String, SimSensor> sensors = {};
  final Set<String> _claimed = {};
  final Map<String, String> _zoneHolder = {};
  List<BayOffer> _offers = const [];
  List<_Zone> _zones = const [];

  GatePhase gate = GatePhase.closed;
  double gateOpen = 0;
  GatePhase exitGate = GatePhase.closed;
  double exitGateOpen = 0;
  bool running = false;
  bool paused = false;
  bool awaitServer = false;
  double speed = 1;
  int _order = 0;
  int _nextLogId = 0;
  double _elapsed = 0;

  /// Smallest centre-to-centre distance ever seen between two vehicles on the road.
  double closestApproach = double.infinity;

  List<BayOffer> get offers => _offers;

  set offers(List<BayOffer> value) {
    _offers = value;
    _zones = _buildZones(value);
  }

  static Offset queueMark(int index) =>
      Offset(turnAwayX - index * queueGap, laneY);

  static Rect viewBay(Rect stored) => stored.shift(const Offset(apron, 0));

  /// The road a bay opens onto.
  static double roadFor(Rect stored) {
    final cy = viewBay(stored).center.dy;
    if (cy < northY) {
      return northY;
    }
    if (cy > southY) {
      return southY;
    }
    return laneY;
  }

  static Offset mouthOf(Rect stored) =>
      Offset(viewBay(stored).center.dx, roadFor(stored));

  /// From the entry gate to the bay centre.
  static List<Offset> approach(Rect stored) {
    final road = roadFor(stored);
    final mouth = mouthOf(stored);
    return [
      entry,
      if (road != laneY) Offset(westX, road),
      mouth,
      viewBay(stored).center,
    ];
  }

  /// From the bay centre out through the exit gate. The first leg is driven in reverse.
  static List<Offset> departure(Rect stored) {
    final road = roadFor(stored);
    return [
      mouthOf(stored),
      Offset(eastX, road),
      if (road != laneY) const Offset(eastX, laneY),
      const Offset(outX, laneY),
    ];
  }

  int get movers => vehicles.where(_moving).length;

  int get parkedCount =>
      vehicles.where((item) => item.motion == SimMotion.parked).length;

  int get rejectedCount =>
      vehicles.where((item) => item.motion == SimMotion.rejected).length;

  bool isClaimed(String code) => _claimed.contains(code);

  void start() {
    running = true;
    paused = false;
    if (vehicles.isEmpty) {
      _note('Waiting for vehicles at the entry gate.');
    }
  }

  void pause() {
    if (!running || paused) return;
    paused = true;
    record('Simulation paused.', SimLogKind.control);
  }

  void resume() {
    if (running && paused) {
      paused = false;
      record('Simulation resumed.', SimLogKind.control);
    }
  }

  void reset() {
    vehicles.clear();
    sensors.clear();
    _claimed.clear();
    _zoneHolder.clear();
    timeline.clear();
    _elapsed = 0;
    _order = 0;
    gate = GatePhase.closed;
    gateOpen = 0;
    exitGate = GatePhase.closed;
    exitGateOpen = 0;
    running = false;
    paused = false;
    awaitServer = false;
    closestApproach = double.infinity;
    _note('Yard view cleared. Customer bookings were not changed.');
  }

  /// Local preview only: vehicles with no server booking.
  void spawn(int count, {bool singleBike = false}) {
    reset();
    final total = count.clamp(1, 10);
    var booked = 0;
    for (var index = 0; index < total; index++) {
      final authorized = total == 10
          ? index < 8
          : total == 5
          ? index < 4
          : true;
      if (authorized) {
        booked += 1;
      }
      final bike = singleBike || (total >= 8 && (index == 6 || index == 7));
      final vehicle = SimVehicle(
        id: 'demo-${index + 1}',
        plate: 'DEMO-${(index + 1).toString().padLeft(2, '0')}',
        driverId: 'demo-driver-${index + 1}',
        bookingId: authorized ? 'demo-booking-${index + 1}' : null,
        bike: bike,
        tokenValid: authorized,
        queueIndex: index,
        position: queueMark(index),
        order: _order++,
      );
      vehicle.route = [queueMark(index)];
      if (authorized) {
        vehicle.slotCode = _claim(bike);
        if (vehicle.slotCode == null) {
          vehicle.tokenValid = false;
          vehicle.rejectReason = 'No suitable bay is free';
        }
      } else {
        vehicle.rejectReason = index.isEven
            ? 'Booking token already used'
            : 'Booking window has expired';
      }
      vehicles.add(vehicle);
    }
    for (final offer in _offers.where((item) => item.maintenance)) {
      sensors[offer.code] = SimSensor.sensorError;
    }
    _note(
      'Queued $total preview vehicles. $booked carry a booking. ${total - booked} do not.',
    );
  }

  /// Local preview only: assign a turned-away vehicle to a bay.
  bool register(String vehicleId, String slotCode) {
    final vehicle = vehicles.where((item) => item.id == vehicleId).firstOrNull;
    final offer = _offers.where((item) => item.code == slotCode).firstOrNull;
    if (vehicle == null ||
        vehicle.motion != SimMotion.rejected ||
        offer == null) {
      return false;
    }
    if (!offer.selectable ||
        offer.bike != vehicle.bike ||
        _claimed.contains(slotCode)) {
      return false;
    }
    _claimed.add(slotCode);
    vehicle.slotCode = slotCode;
    vehicle.tokenValid = true;
    vehicle.rejectReason = null;
    _requeue(vehicle);
    _note(
      '${vehicle.plate} was registered for $slotCode and returns to the queue.',
    );
    return true;
  }

  /// Sends a parked vehicle out. The caller confirms the exit with the server first.
  void beginExit(String vehicleId) {
    final vehicle = vehicles
        .where(
          (item) => item.id == vehicleId && item.motion == SimMotion.parked,
        )
        .firstOrNull;
    if (vehicle == null) {
      return;
    }
    final offer = _offers
        .where((item) => item.code == vehicle.slotCode)
        .firstOrNull;
    if (offer == null) {
      return;
    }
    vehicle.leaving = true;
    vehicle.motion = SimMotion.exiting;
    vehicle.route = departure(offer.stored);
    vehicle.leg = 0;
    vehicle.reverseLegs = 1;
    _note('${vehicle.plate} is leaving ${vehicle.slotCode}.');
  }

  void tick(double dt) {
    if (!running || paused) {
      return;
    }
    if (!dt.isFinite || dt <= 0) return;
    final scaled = dt * speed;
    _elapsed += scaled;
    _advanceEntryGate(scaled);
    _advanceExitGate(scaled);
    _handleFront(scaled);
    final ordered =
        vehicles
            .where(
              (item) => !item.offstage && item.motion != SimMotion.completed,
            )
            .toList()
          ..sort((a, b) => a.order.compareTo(b.order));
    for (final vehicle in ordered) {
      _move(vehicle, scaled);
    }
    _measureSpacing();
    _prune();
  }

  void ensureQueued({
    required String id,
    required String plate,
    required String driverId,
    required String? bookingId,
    required bool bike,
    String? slotCode,
  }) {
    if (vehicles.any((item) => item.id == id)) {
      return;
    }
    final index = _waiting().length;
    final vehicle = SimVehicle(
      id: id,
      plate: plate,
      driverId: driverId,
      bookingId: bookingId,
      bike: bike,
      tokenValid: false,
      queueIndex: index,
      position: running ? _arrivalPoint() : queueMark(index),
      order: _order++,
    );
    vehicle.slotCode = slotCode;
    vehicle.route = [queueMark(index)];
    vehicles.add(vehicle);
  }

  void acceptFromServer(String id, String slotCode, String sessionId) {
    final vehicle = vehicles.where((item) => item.id == id).firstOrNull;
    if (vehicle == null || slotCode.isEmpty || sessionId.isEmpty) {
      return;
    }
    if (vehicle.serverAccepted && vehicle.slotCode != slotCode) {
      _release(vehicle.slotCode);
    }
    vehicle.slotCode = slotCode;
    vehicle.sessionId = sessionId;
    vehicle.serverAccepted = true;
    vehicle.tokenValid = true;
    vehicle.rejectReason = null;
    _claimed.add(slotCode);
    if (vehicle.motion == SimMotion.rejected) {
      _requeue(vehicle);
    }
  }

  void rejectFromServer(String id, String reason) {
    final vehicle = vehicles.where((item) => item.id == id).firstOrNull;
    if (vehicle == null ||
        vehicle.motion == SimMotion.parked ||
        _moving(vehicle)) {
      return;
    }
    _turnAway(vehicle, reason);
  }

  void placeParked({
    required String id,
    required String plate,
    required String driverId,
    required bool bike,
    required String slotCode,
    required String sessionId,
    String? bookingId,
  }) {
    final offer = _offers.where((item) => item.code == slotCode).firstOrNull;
    if (offer == null) {
      return;
    }
    final existing = vehicles.where((item) => item.id == id).firstOrNull;
    if (existing != null &&
        existing.sessionId == sessionId &&
        (existing.motion == SimMotion.exiting ||
            existing.motion == SimMotion.completed)) {
      return;
    }
    if (existing?.slotCode != null &&
        existing!.slotCode != slotCode &&
        existing.serverAccepted) {
      _release(existing.slotCode);
    }
    final vehicle =
        existing ??
        SimVehicle(
          id: id,
          plate: plate,
          driverId: driverId,
          bookingId: bookingId,
          bike: bike,
          tokenValid: true,
          queueIndex: 0,
          position: viewBay(offer.stored).center,
          order: _order++,
        );
    vehicle.motion = SimMotion.parked;
    vehicle.slotCode = slotCode;
    vehicle.sessionId = sessionId;
    vehicle.serverAccepted = true;
    vehicle.parkRecorded = true;
    vehicle.offstage = false;
    vehicle.position = viewBay(offer.stored).center;
    vehicle.angle = roadFor(offer.stored) < viewBay(offer.stored).center.dy
        ? math.pi / 2
        : -math.pi / 2;
    vehicle.route = const [];
    _releaseAllZones(vehicle);
    _claimed.add(slotCode);
    sensors[slotCode] = SimSensor.occupied;
    if (existing == null) {
      vehicles.add(vehicle);
    }
    _compact();
  }

  /// Takes a vehicle out of the view, for example a test vehicle whose records were deleted.
  void remove(String id) {
    final vehicle = vehicles.where((item) => item.id == id).firstOrNull;
    if (vehicle == null) {
      return;
    }
    final code = vehicle.slotCode;
    if (code != null &&
        !vehicle.exitRecorded &&
        (vehicle.serverAccepted || !awaitServer)) {
      _release(code);
      sensors.remove(code);
    }
    _releaseAllZones(vehicle);
    vehicles.remove(vehicle);
    _compact();
  }

  void dropRejected(String plate) {
    vehicles.removeWhere(
      (item) => item.plate == plate && item.motion == SimMotion.rejected,
    );
  }

  void confirmExit(String id) {
    final vehicle = vehicles.where((item) => item.id == id).firstOrNull;
    if (vehicle == null || vehicle.exitRecorded) return;
    vehicle.exitRecorded = true;
    _release(vehicle.slotCode);
  }

  // Queue and gate.

  List<SimVehicle> _waiting() {
    return vehicles
        .where(
          (item) =>
              item.motion == SimMotion.queued ||
              item.motion == SimMotion.verifying ||
              item.motion == SimMotion.authorized,
        )
        .toList()
      ..sort((a, b) => a.queueIndex.compareTo(b.queueIndex));
  }

  Offset _arrivalPoint() {
    final offstageLeft = vehicles
        .where(
          (item) =>
              !item.offstage &&
              item.position.dx < 0 &&
              item.position.dy == laneY,
        )
        .length;
    return Offset(-40 - offstageLeft * queueGap, laneY);
  }

  void _handleFront(double scaled) {
    final waiting = _waiting();
    if (waiting.isEmpty) {
      return;
    }
    final front = waiting.first;
    final atGate = (front.position - queueMark(0)).distance < 0.5;
    if (!atGate) {
      return;
    }
    if (front.motion == SimMotion.queued) {
      front.motion = SimMotion.verifying;
      front.verifyLeft = 0.35;
      _note('${front.plate} is at the entry gate.');
      return;
    }
    if (front.motion == SimMotion.verifying) {
      front.verifyLeft -= scaled;
      if (front.verifyLeft > 0) {
        return;
      }
      _decide(front);
    }
    if (front.motion == SimMotion.authorized &&
        gate == GatePhase.open &&
        gateOpen >= 1) {
      final offer = _offers
          .where((item) => item.code == front.slotCode)
          .firstOrNull;
      if (offer == null) {
        // The server already assigned this bay; wait at the open gate until the layout shows it.
        return;
      }
      front.motion = SimMotion.entering;
      front.route = approach(offer.stored);
      front.leg = 0;
      front.reverseLegs = 0;
      _compact();
    }
  }

  void _decide(SimVehicle vehicle) {
    if (awaitServer && !vehicle.serverAccepted) {
      vehicle.motion = SimMotion.verifying;
      return;
    }
    if (vehicle.serverAccepted && vehicle.slotCode != null) {
      vehicle.motion = SimMotion.authorized;
      _note('Entry authorized for ${vehicle.plate} to ${vehicle.slotCode}.');
      return;
    }
    if (!vehicle.tokenValid || vehicle.slotCode == null) {
      _turnAway(
        vehicle,
        vehicle.rejectReason ??
            (vehicle.tokenValid
                ? 'No suitable bay is free'
                : 'No valid booking token'),
      );
      return;
    }
    vehicle.motion = SimMotion.authorized;
    _note('Entry authorized for ${vehicle.plate} to ${vehicle.slotCode}.');
  }

  void _turnAway(SimVehicle vehicle, String reason) {
    if (vehicle.serverAccepted || !awaitServer) _release(vehicle.slotCode);
    vehicle.motion = SimMotion.rejected;
    vehicle.rejectReason = reason;
    vehicle.serverAccepted = false;
    vehicle.requeue = false;
    vehicle.slotCode = null;
    vehicle.route = [
      Offset(vehicle.position.dx, vehicle.position.dy),
      Offset(vehicle.position.dx, -40),
    ];
    vehicle.leg = 0;
    vehicle.reverseLegs = 0;
    _compact();
    _note('Entry refused for ${vehicle.plate}: $reason');
  }

  void _requeue(SimVehicle vehicle) {
    vehicle.requeue = true;
    if (vehicle.offstage) {
      _comeBack(vehicle);
    }
  }

  void _comeBack(SimVehicle vehicle) {
    vehicle.requeue = false;
    vehicle.offstage = false;
    vehicle.motion = SimMotion.queued;
    vehicle.order = _order++;
    vehicle.position = _arrivalPoint();
    vehicle.queueIndex = 1 << 20;
    _compact();
  }

  void _compact() {
    final waiting = _waiting();
    for (var index = 0; index < waiting.length; index++) {
      final vehicle = waiting[index];
      vehicle.queueIndex = index;
      vehicle.route = [queueMark(index)];
      vehicle.leg = 0;
      vehicle.reverseLegs = 0;
    }
  }

  void _advanceEntryGate(double scaled) {
    final wantsOpen = vehicles.any(
      (item) =>
          !item.offstage &&
          ((item.motion == SimMotion.authorized &&
                  (item.position - queueMark(0)).distance < 0.5) ||
              (item.motion == SimMotion.entering &&
                  item.position.dx < entryGateX + 30 &&
                  item.position.dx > entryGateX - 40)),
    );
    if (wantsOpen) {
      gateOpen = (gateOpen + scaled / _gateTime).clamp(0.0, 1.0);
      gate = gateOpen >= 1 ? GatePhase.open : GatePhase.opening;
    } else {
      gateOpen = (gateOpen - scaled / _gateTime).clamp(0.0, 1.0);
      gate = gateOpen <= 0 ? GatePhase.closed : GatePhase.closing;
    }
  }

  void _advanceExitGate(double scaled) {
    final wantsOpen = vehicles.any(
      (item) =>
          !item.offstage &&
          item.motion == SimMotion.exiting &&
          item.bayCleared &&
          (item.position - exit).distance < 70 &&
          item.position.dx < exitGateX + 30,
    );
    if (wantsOpen) {
      exitGateOpen = (exitGateOpen + scaled / _gateTime).clamp(0.0, 1.0);
      exitGate = exitGateOpen >= 1 ? GatePhase.open : GatePhase.opening;
    } else {
      exitGateOpen = (exitGateOpen - scaled / _gateTime).clamp(0.0, 1.0);
      exitGate = exitGateOpen <= 0 ? GatePhase.closed : GatePhase.closing;
    }
  }

  // Movement.

  bool _moving(SimVehicle vehicle) {
    return vehicle.motion == SimMotion.entering ||
        vehicle.motion == SimMotion.moving ||
        vehicle.motion == SimMotion.parking ||
        vehicle.motion == SimMotion.exiting;
  }

  bool _onRoad(SimVehicle vehicle) {
    return !vehicle.offstage &&
        vehicle.motion != SimMotion.parked &&
        vehicle.motion != SimMotion.completed;
  }

  void _move(SimVehicle vehicle, double scaled) {
    vehicle.blocked = false;
    var budget = cruise * scaled;
    while (budget > 1e-9 && vehicle.leg < vehicle.route.length) {
      final target = vehicle.route[vehicle.leg];
      final delta = target - vehicle.position;
      final distance = delta.distance;
      if (distance < 1e-6) {
        vehicle.leg += 1;
        _afterLeg(vehicle);
        continue;
      }
      final step = math.min(budget, distance);
      final next = vehicle.position + delta / distance * step;
      if (!_canMove(vehicle, next)) {
        vehicle.blocked = true;
        break;
      }
      _claimZones(vehicle, next);
      final heading = delta.direction;
      vehicle.angle = vehicle.leg < vehicle.reverseLegs
          ? heading + math.pi
          : heading;
      vehicle.position = next;
      vehicle.travelled += step;
      budget -= step;
      _releaseZones(vehicle);
      if (step >= distance - 1e-9) {
        vehicle.position = target;
        vehicle.leg += 1;
        _afterLeg(vehicle);
      }
      _updateMotion(vehicle);
    }
    if (vehicle.leg >= vehicle.route.length) {
      _arrive(vehicle);
    }
  }

  bool _canMove(SimVehicle vehicle, Offset next) {
    final direction = next - vehicle.position;
    final length = direction.distance;
    if (length == 0) {
      return true;
    }
    final unit = direction / length;
    for (final other in vehicles) {
      if (identical(other, vehicle) || !_onRoad(other)) {
        continue;
      }
      final relative = other.position - vehicle.position;
      final ahead = relative.dx * unit.dx + relative.dy * unit.dy;
      if (ahead <= 0) {
        continue;
      }
      final need = (vehicle.length + other.length) / 2 + 4;
      if ((other.position - next).distance < need) {
        return false;
      }
    }
    if (_crosses(vehicle.position, next, entryGateX - 12) && gateOpen < 1) {
      return false;
    }
    if (_crosses(vehicle.position, next, exitGateX - 12) &&
        (vehicle.position.dy - laneY).abs() < 1 &&
        exitGateOpen < 1) {
      return false;
    }
    for (final zone in _zones) {
      if (!zone.contains(next)) {
        continue;
      }
      final holder = _zoneHolder[zone.id];
      if (holder != null && holder != vehicle.id) {
        return false;
      }
    }
    return true;
  }

  bool _crosses(Offset from, Offset to, double lineX) =>
      from.dx < lineX && to.dx >= lineX;

  void _claimZones(SimVehicle vehicle, Offset next) {
    for (final zone in _zones) {
      if (zone.contains(next)) {
        _zoneHolder[zone.id] = vehicle.id;
      }
    }
  }

  void _releaseZones(SimVehicle vehicle) {
    for (final zone in _zones) {
      if (_zoneHolder[zone.id] == vehicle.id &&
          !zone.contains(vehicle.position)) {
        _zoneHolder.remove(zone.id);
      }
    }
  }

  void _releaseAllZones(SimVehicle vehicle) {
    _zoneHolder.removeWhere((key, value) => value == vehicle.id);
  }

  void _afterLeg(SimVehicle vehicle) {
    if (vehicle.motion == SimMotion.exiting &&
        vehicle.leg == vehicle.reverseLegs &&
        !vehicle.bayCleared) {
      vehicle.bayCleared = true;
      final code = vehicle.slotCode;
      if (code != null) {
        sensors[code] = SimSensor.empty;
        if (!awaitServer) _release(code);
      }
      _note(
        awaitServer
            ? '${vehicle.plate} backed out of $code. The bay remains held.'
            : '${vehicle.plate} cleared $code. The bay sensor reads empty.',
      );
    }
  }

  void _updateMotion(SimVehicle vehicle) {
    if (vehicle.leaving || !_moving(vehicle)) {
      return;
    }
    final code = vehicle.slotCode;
    final offer = _offers.where((item) => item.code == code).firstOrNull;
    if (offer == null) {
      return;
    }
    final toBay = (viewBay(offer.stored).center - vehicle.position).distance;
    if (toBay < 56) {
      vehicle.motion = SimMotion.parking;
      if (toBay < 30 && code != null) {
        sensors[code] = SimSensor.vehicleDetected;
      }
    } else if (vehicle.position.dx > entryGateX + 30) {
      vehicle.motion = SimMotion.moving;
    }
  }

  void _arrive(SimVehicle vehicle) {
    switch (vehicle.motion) {
      case SimMotion.entering:
      case SimMotion.moving:
      case SimMotion.parking:
        vehicle.motion = SimMotion.parked;
        vehicle.route = const [];
        final code = vehicle.slotCode;
        if (code != null) {
          sensors[code] = SimSensor.occupied;
        }
        _releaseAllZones(vehicle);
        _note(
          awaitServer
              ? '${vehicle.plate} reached $code.'
              : '${vehicle.plate} parked in $code. The bay sensor reads occupied.',
        );
      case SimMotion.exiting:
        vehicle.motion = SimMotion.completed;
        vehicle.offstage = true;
        vehicle.route = const [];
        _releaseAllZones(vehicle);
        _note('${vehicle.plate} passed the exit gate.');
      case SimMotion.rejected:
        if (vehicle.route.isNotEmpty) {
          vehicle.route = const [];
          vehicle.offstage = true;
        }
        if (vehicle.requeue) {
          _comeBack(vehicle);
        }
      default:
        break;
    }
  }

  void _measureSpacing() {
    final road = vehicles
        .where(
          (item) =>
              _onRoad(item) && item.position.dx > -20 && item.position.dy > -20,
        )
        .toList();
    for (var a = 0; a < road.length; a++) {
      for (var b = a + 1; b < road.length; b++) {
        final distance = (road[a].position - road[b].position).distance;
        if (distance < closestApproach) {
          closestApproach = distance;
        }
      }
    }
  }

  void _prune() {
    final done = vehicles
        .where(
          (item) => item.motion == SimMotion.completed && item.exitRecorded,
        )
        .toList();
    if (done.length > 20) {
      for (final item in done.take(done.length - 20)) {
        vehicles.remove(item);
      }
    }
  }

  // Bays.

  String? _claim(bool bike) {
    for (final offer in _offers) {
      if (offer.bike == bike &&
          offer.selectable &&
          !_claimed.contains(offer.code)) {
        _claimed.add(offer.code);
        return offer.code;
      }
    }
    return null;
  }

  void _release(String? code) {
    if (code != null) {
      _claimed.remove(code);
    }
  }

  static List<_Zone> _buildZones(List<BayOffer> offers) {
    final zones = <String, _Zone>{
      'east-merge': const _Zone('east-merge', Offset(eastX, laneY), 36),
    };
    for (final offer in offers) {
      final mouth = mouthOf(offer.stored);
      final id = 'mouth:${mouth.dx.round()}:${mouth.dy.round()}';
      zones[id] = _Zone(id, mouth, 40);
    }
    return zones.values.toList();
  }

  void _note(String message) => record(message, SimLogKind.movement);

  void record(String message, SimLogKind kind) {
    timeline.insert(0, (
      id: _nextLogId++,
      elapsed: Duration(milliseconds: (_elapsed * 1000).round()),
      message: message,
      kind: kind,
    ));
    if (timeline.length > 30) {
      timeline.removeLast();
    }
  }
}
