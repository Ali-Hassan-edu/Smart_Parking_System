import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/domain/simulation_engine.dart';

void main() {
  test(
    'ten vehicles: eight park at the same time, two are turned away, then registered',
    () {
      final engine = SimulationEngine()..offers = _yard();
      final watch = _Watch(engine);
      engine.speed = 4;
      engine.spawn(10);
      engine.start();

      expect(engine.vehicles.where((item) => item.tokenValid).length, 8);
      expect(engine.vehicles[6].bike, isTrue);
      expect(engine.vehicles[7].bike, isTrue);

      watch.run(
        () =>
            engine.parkedCount == 8 &&
            engine.rejectedCount == 2 &&
            engine.vehicles
                .where((v) => v.motion == SimMotion.rejected)
                .every((v) => v.offstage),
      );
      expect(
        watch.maxMovers,
        greaterThan(1),
        reason: 'vehicles should drive at the same time',
      );
      expect(_parkedCodes(engine).length, 8);
      expect(
        engine.vehicles
            .where((item) => item.motion == SimMotion.rejected)
            .every((item) => item.slotCode == null),
        isTrue,
      );

      final rejected = engine.vehicles
          .where((item) => item.motion == SimMotion.rejected)
          .toList();
      final free = _freeCodes(engine);
      expect(engine.register(rejected[0].id, free.first), isTrue);
      expect(engine.register(rejected[1].id, free.first), isFalse);
      expect(engine.register(rejected[1].id, free[1]), isTrue);

      watch.run(() => engine.parkedCount == 10);
      expect(_parkedCodes(engine).length, 10);
      expect(
        engine.sensors.values
            .where((item) => item == SimSensor.occupied)
            .length,
        10,
      );
      watch.expectSafe();
    },
  );

  test(
    'all parked vehicles leave together through the exit gate without touching',
    () {
      final engine = SimulationEngine()..offers = _yard();
      final watch = _Watch(engine);
      engine.speed = 4;
      engine.spawn(8);
      engine.start();
      watch.run(() => engine.parkedCount == 8);
      final codes = _parkedCodes(engine);

      for (final vehicle in engine.vehicles.toList()) {
        engine.beginExit(vehicle.id);
      }
      watch.run(
        () =>
            engine.vehicles.every((item) => item.motion == SimMotion.completed),
      );
      expect(watch.maxMovers, greaterThan(1));
      for (final code in codes) {
        expect(engine.sensors[code], SimSensor.empty);
        expect(engine.isClaimed(code), isFalse);
      }
      expect(engine.vehicles.every((item) => item.bayCleared), isTrue);
      watch.expectSafe();
    },
  );

  test('vehicles keep moving while others back out across their lane', () {
    final engine = SimulationEngine()..offers = _yard();
    final watch = _Watch(engine);
    engine.speed = 4;
    engine.spawn(4);
    engine.start();
    watch.run(() => engine.parkedCount == 4);
    for (final vehicle in engine.vehicles.toList()) {
      engine.beginExit(vehicle.id);
    }
    for (var index = 0; index < 6; index++) {
      engine.ensureQueued(
        id: 'late-$index',
        plate: 'LATE-$index',
        driverId: 'd',
        bookingId: 'b',
        bike: false,
      );
      engine.acceptFromServer(
        'late-$index',
        'A-${(index + 11).toString().padLeft(2, '0')}',
        's-$index',
      );
    }
    watch.run(
      () =>
          engine.parkedCount == 6 &&
          engine.vehicles
                  .where((v) => v.motion == SimMotion.completed)
                  .length ==
              4,
    );
    watch.expectSafe();
  });

  test('one car and one bike each take a matching bay', () {
    final car = SimulationEngine()..offers = _yard();
    car.speed = 4;
    car.spawn(1);
    car.start();
    _Watch(car).run(() => car.parkedCount == 1);
    expect(car.vehicles.single.slotCode!.startsWith('A-'), isTrue);

    final bike = SimulationEngine()..offers = _yard();
    bike.speed = 4;
    bike.spawn(1, singleBike: true);
    bike.start();
    _Watch(bike).run(() => bike.parkedCount == 1);
    expect(bike.vehicles.single.slotCode!.startsWith('B-'), isTrue);
  });

  test(
    'a full yard turns the arrival away and a pause holds the vehicle still',
    () {
      final full = SimulationEngine()..offers = _yard(occupied: true);
      full.speed = 4;
      full.spawn(1);
      full.start();
      _Watch(full).run(() => full.rejectedCount == 1);
      expect(full.vehicles.single.rejectReason, 'No suitable bay is free');
      expect(full.parkedCount, 0);

      final engine = SimulationEngine()..offers = _yard();
      engine.spawn(1);
      engine.start();
      _Watch(
        engine,
      ).run(() => engine.vehicles.single.motion == SimMotion.moving);
      final before = engine.vehicles.single.position;
      engine.pause();
      for (var step = 0; step < 20; step++) {
        engine.tick(0.05);
      }
      expect(engine.vehicles.single.position, before);
      engine.resume();
      engine.tick(0.05);
      expect(engine.vehicles.single.position, isNot(before));
    },
  );

  test('the gate waits for the server before a vehicle can enter', () {
    final engine = SimulationEngine()..offers = _yard();
    engine.awaitServer = true;
    engine.speed = 4;
    engine.ensureQueued(
      id: 'booking-1',
      plate: 'FIX-01',
      driverId: 'driver',
      bookingId: 'booking-1',
      bike: false,
      slotCode: 'A-01',
    );
    engine.start();
    _Watch(
      engine,
    ).run(() => engine.vehicles.single.motion == SimMotion.verifying);
    for (var step = 0; step < 60; step++) {
      engine.tick(0.05);
    }
    expect(engine.vehicles.single.motion, SimMotion.verifying);
    expect(engine.gateOpen, 0);
    expect(
      engine.vehicles.single.position.dx,
      lessThan(SimulationEngine.entryGateX),
    );

    engine.rejectFromServer(
      'booking-1',
      'This pass was already used for entry.',
    );
    expect(engine.rejectedCount, 1);
    engine.acceptFromServer('booking-1', 'A-02', 'session-1');
    _Watch(engine).run(() => engine.parkedCount == 1);
    expect(engine.vehicles.single.slotCode, 'A-02');
  });

  test(
    'an approved vehicle waits at the gate while the bays reload instead of being turned away',
    () {
      final engine = SimulationEngine()..offers = _yard();
      engine.awaitServer = true;
      engine.speed = 4;
      engine.ensureQueued(
        id: 'booking-1',
        plate: 'FIX-01',
        driverId: 'driver',
        bookingId: 'booking-1',
        bike: false,
        slotCode: 'A-01',
      );
      engine.start();
      _Watch(
        engine,
      ).run(() => engine.vehicles.single.motion == SimMotion.verifying);
      engine.offers = const [];
      engine.acceptFromServer('booking-1', 'A-01', 'session-1');
      for (var step = 0; step < 80; step++) {
        engine.tick(0.05);
      }
      expect(engine.rejectedCount, 0);
      expect(engine.vehicles.single.motion, SimMotion.authorized);
      engine.offers = _yard();
      _Watch(engine).run(() => engine.parkedCount == 1);
      expect(engine.vehicles.single.slotCode, 'A-01');
    },
  );

  test(
    'a single step moves a vehicle by its speed, not along the whole route',
    () {
      final engine = SimulationEngine()..offers = _yard();
      engine.spawn(2);
      expect(
        (engine.vehicles[0].position - engine.vehicles[1].position).distance,
        closeTo(SimulationEngine.queueGap, 0.1),
      );
      engine.start();
      _Watch(engine).run(
        () =>
            engine.vehicles.first.motion == SimMotion.entering &&
            !engine.vehicles.first.blocked,
      );
      final before = engine.vehicles.first.travelled;
      engine.tick(0.05);
      expect(
        engine.vehicles.first.travelled - before,
        lessThanOrEqualTo(SimulationEngine.cruise * 0.05 + 1e-6),
      );
    },
  );

  test('reset clears the view and reports that bookings were not changed', () {
    final engine = SimulationEngine()..offers = _yard(maintenanceCode: 'A-30');
    engine.spawn(1);
    expect(engine.sensors['A-30'], SimSensor.sensorError);
    engine.reset();
    expect(engine.vehicles, isEmpty);
    expect(engine.log.single, contains('Customer bookings were not changed'));
  });

  test(
    'a server-backed bay stays claimed until the completed exit is acknowledged',
    () {
      final engine = SimulationEngine()
        ..offers = _yard()
        ..awaitServer = true
        ..speed = 4;
      engine.placeParked(
        id: 'a',
        plate: 'A',
        driverId: 'd',
        bike: false,
        slotCode: 'A-01',
        sessionId: 's',
      );
      engine.start();
      engine.beginExit('a');
      _Watch(
        engine,
      ).run(() => engine.vehicles.single.motion == SimMotion.completed);
      expect(engine.vehicles.single.bayCleared, isTrue);
      expect(engine.isClaimed('A-01'), isTrue);
      engine.confirmExit('a');
      engine.confirmExit('a');
      expect(engine.isClaimed('A-01'), isFalse);
      expect(engine.vehicles.single.exitRecorded, isTrue);
    },
  );

  test(
    'a rejected waiting vehicle cannot release the claim of an active visit',
    () {
      final engine = SimulationEngine()
        ..offers = _yard()
        ..awaitServer = true;
      engine.placeParked(
        id: 'a',
        plate: 'A',
        driverId: 'd',
        bike: false,
        slotCode: 'A-01',
        sessionId: 's',
      );
      engine.ensureQueued(
        id: 'b',
        plate: 'B',
        driverId: 'd',
        bookingId: 'b',
        bike: false,
        slotCode: 'A-01',
      );
      engine.rejectFromServer('b', 'Already occupied');
      expect(engine.isClaimed('A-01'), isTrue);
      engine.remove('a');
      expect(engine.isClaimed('A-01'), isFalse);
    },
  );

  test('confirmed server parking reconciles an in-flight local arrival', () {
    final engine = SimulationEngine()
      ..offers = _yard()
      ..awaitServer = true
      ..speed = 4;
    engine.ensureQueued(
      id: 'a',
      plate: 'A',
      driverId: 'd',
      bookingId: 'a',
      bike: false,
      slotCode: 'A-01',
    );
    engine.acceptFromServer('a', 'A-01', 's');
    engine.start();
    _Watch(engine).run(() => engine.movers == 1);
    engine.placeParked(
      id: 'a',
      plate: 'A',
      driverId: 'd',
      bike: false,
      slotCode: 'A-01',
      sessionId: 's',
    );
    expect(engine.vehicles.single.motion, SimMotion.parked);
    expect(engine.vehicles.single.parkRecorded, isTrue);
    expect(engine.isClaimed('A-01'), isTrue);
  });

  test('control logs use simulation time and stay frozen on pause', () {
    final engine = SimulationEngine()..start();
    engine.tick(0.5);
    engine.pause();
    engine.tick(10);
    engine.resume();
    expect(engine.timeline.first.kind, SimLogKind.control);
    expect(engine.timeline.first.elapsed, const Duration(milliseconds: 500));
    expect(engine.timeline[1].elapsed, engine.timeline.first.elapsed);
  });
}

/// Runs the engine and checks the safety rules on every step.
class _Watch {
  _Watch(this.engine);

  final SimulationEngine engine;
  int maxMovers = 0;
  final List<String> violations = [];
  final Map<String, Offset> _last = {};

  void run(bool Function() done) {
    var steps = 0;
    while (!done() && steps < 20000) {
      engine.tick(0.05);
      steps += 1;
      _check();
    }
    expect(done(), isTrue, reason: 'stopped after $steps steps');
  }

  void _check() {
    if (engine.movers > maxMovers) {
      maxMovers = engine.movers;
    }
    for (final gone in engine.vehicles.where((v) => v.offstage)) {
      _last.remove(gone.id);
    }
    final active = engine.vehicles
        .where((v) => !v.offstage && v.motion != SimMotion.completed)
        .toList();
    for (final vehicle in active) {
      final last = _last[vehicle.id];
      if (last != null) {
        if ((vehicle.position - last).distance >
            SimulationEngine.cruise * engine.speed * 0.05 + 1e-6) {
          violations.add(
            '${vehicle.plate} jumped from $last to ${vehicle.position}',
          );
        }
        if (last.dx < SimulationEngine.entryGateX - 12 &&
            vehicle.position.dx >= SimulationEngine.entryGateX - 12 &&
            engine.gateOpen < 1) {
          violations.add('${vehicle.plate} passed a closed entry gate');
        }
        if (last.dx < SimulationEngine.exitGateX - 12 &&
            vehicle.position.dx >= SimulationEngine.exitGateX - 12 &&
            engine.exitGateOpen < 1) {
          violations.add('${vehicle.plate} passed a closed exit gate');
        }
      }
      _last[vehicle.id] = vehicle.position;
      if (vehicle.motion == SimMotion.parked) {
        continue;
      }
      for (final offer in engine.offers) {
        if (offer.code == vehicle.slotCode) {
          continue;
        }
        if (SimulationEngine.viewBay(
          offer.stored,
        ).deflate(2).contains(vehicle.position)) {
          violations.add('${vehicle.plate} drove through ${offer.code}');
        }
      }
    }
    final onRoad = active
        .where(
          (v) =>
              v.motion != SimMotion.parked &&
              v.position.dx > -20 &&
              v.position.dy > -20,
        )
        .toList();
    for (var a = 0; a < onRoad.length; a++) {
      for (var b = a + 1; b < onRoad.length; b++) {
        if (_overlap(onRoad[a], onRoad[b])) {
          violations.add(
            '${onRoad[a].plate} overlapped ${onRoad[b].plate} at ${onRoad[a].position} / ${onRoad[b].position}',
          );
        }
      }
    }
    final parked = active.where((v) => v.motion == SimMotion.parked).toList();
    for (final mover in onRoad) {
      for (final still in parked) {
        if (_overlap(mover, still)) {
          violations.add('${mover.plate} touched parked ${still.plate}');
        }
      }
    }
  }

  void expectSafe() {
    expect(violations.take(5).toList(), isEmpty);
  }
}

/// Oriented rectangle overlap (separating axis test).
bool _overlap(SimVehicle a, SimVehicle b) {
  final corners = [_corners(a), _corners(b)];
  for (final shape in corners) {
    for (var i = 0; i < 4; i++) {
      final edge = shape[(i + 1) % 4] - shape[i];
      final axis = Offset(-edge.dy, edge.dx);
      double minA = double.infinity,
          maxA = -double.infinity,
          minB = double.infinity,
          maxB = -double.infinity;
      for (final p in corners[0]) {
        final d = p.dx * axis.dx + p.dy * axis.dy;
        minA = d < minA ? d : minA;
        maxA = d > maxA ? d : maxA;
      }
      for (final p in corners[1]) {
        final d = p.dx * axis.dx + p.dy * axis.dy;
        minB = d < minB ? d : minB;
        maxB = d > maxB ? d : maxB;
      }
      if (maxA < minB || maxB < minA) {
        return false;
      }
    }
  }
  return true;
}

List<Offset> _corners(SimVehicle vehicle) {
  final forward = Offset.fromDirection(vehicle.angle, vehicle.length / 2);
  final side = Offset.fromDirection(
    vehicle.angle + 1.5707963,
    vehicle.breadth / 2,
  );
  final c = vehicle.position;
  return [
    c + forward + side,
    c + forward - side,
    c - forward - side,
    c - forward + side,
  ];
}

Set<String> _parkedCodes(SimulationEngine engine) {
  return engine.vehicles
      .where((item) => item.motion == SimMotion.parked)
      .map((item) => item.slotCode!)
      .toSet();
}

List<String> _freeCodes(SimulationEngine engine) {
  return [
    for (final offer in engine.offers)
      if (offer.selectable && !offer.bike && !engine.isClaimed(offer.code))
        offer.code,
  ];
}

List<BayOffer> _yard({bool occupied = false, String? maintenanceCode}) {
  return [
    for (var index = 0; index < 30; index++)
      BayOffer(
        code: 'A-${(index + 1).toString().padLeft(2, '0')}',
        stored: Rect.fromLTWH(
          48.0 + (index % 10) * 90,
          index < 10
              ? 128
              : index < 20
              ? 20
              : 240,
          72,
          52,
        ),
        bike: false,
        reserved: false,
        occupied: occupied,
        maintenance:
            maintenanceCode == 'A-${(index + 1).toString().padLeft(2, '0')}',
      ),
    for (var index = 0; index < 10; index++)
      BayOffer(
        code: 'B-${(index + 1).toString().padLeft(2, '0')}',
        stored: Rect.fromLTWH(48.0 + index * 90, 348, 72, 48),
        bike: true,
        reserved: false,
        occupied: occupied,
        maintenance: false,
      ),
  ];
}
