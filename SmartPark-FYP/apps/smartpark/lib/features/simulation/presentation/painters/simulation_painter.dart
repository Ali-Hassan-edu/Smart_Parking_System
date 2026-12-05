import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/simulation/domain/simulation_engine.dart';
import 'package:smartpark/shared/widgets/art/vehicle_art.dart';

class SimulationPainter extends CustomPainter {
  const SimulationPainter({
    required this.bays,
    required this.vehicles,
    required this.gateOpen,
    required this.sensors,
    this.exitGateOpen = 0,
    this.selectedId,
    this.reduceMotion = false,
  });

  final List<BayOffer> bays;
  final List<SimVehicle> vehicles;
  final double gateOpen;
  final double exitGateOpen;
  final Map<String, SimSensor> sensors;
  final String? selectedId;
  final bool reduceMotion;

  static const _road = 28.0;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.scale(
      size.width / SimulationEngine.width,
      size.height / SimulationEngine.height,
    );
    final frame = RRect.fromRectAndRadius(
      const Rect.fromLTWH(
        0,
        0,
        SimulationEngine.width,
        SimulationEngine.height,
      ),
      const Radius.circular(16),
    );
    canvas.clipRRect(frame);
    canvas.drawRRect(frame, Paint()..color = AppColors.primary);
    canvas.drawRect(
      const Rect.fromLTWH(
        0,
        0,
        SimulationEngine.apron,
        SimulationEngine.height,
      ),
      Paint()..color = const Color(0xFF0B2A3D),
    );
    _roads(canvas);
    for (var index = 0; index < 8; index++) {
      canvas.drawCircle(
        SimulationEngine.queueMark(index),
        2.5,
        Paint()..color = AppColors.border,
      );
    }
    for (final bay in bays) {
      _bay(canvas, bay);
    }
    _gate(
      canvas,
      const Offset(SimulationEngine.entryGateX, SimulationEngine.laneY - 18),
      _gatePosition(gateOpen),
    );
    _gate(
      canvas,
      const Offset(SimulationEngine.exitGateX, SimulationEngine.laneY - 18),
      _gatePosition(exitGateOpen),
    );
    _label(canvas, 'ENTRY', const Offset(SimulationEngine.entryGateX, 172), 14);
    _label(
      canvas,
      'EXIT',
      const Offset(SimulationEngine.exitGateX - 5, 172),
      14,
    );
    _label(canvas, 'QUEUE', const Offset(120, 236), 14);
    _label(
      canvas,
      'TURNED AWAY',
      const Offset(SimulationEngine.turnAwayX - 60, 24),
      13,
    );
    for (final vehicle in vehicles) {
      if (vehicle.offstage || vehicle.motion == SimMotion.completed) {
        continue;
      }
      if (!reduceMotion || vehicle.motion == SimMotion.parked) {
        _vehicle(canvas, vehicle, vehicle.position, vehicle.angle);
      } else if (vehicle.motion == SimMotion.queued ||
          vehicle.motion == SimMotion.verifying && !vehicle.serverAccepted) {
        _vehicle(
          canvas,
          vehicle,
          SimulationEngine.queueMark(vehicle.queueIndex),
          0,
        );
      }
    }
    canvas.restore();
  }

  void _roads(Canvas canvas) {
    final paint = Paint()..color = AppColors.primaryContainer;
    const half = _road / 2;
    final roads = <Rect>[
      // Apron approach and the turn-away road.
      Rect.fromLTRB(
        0,
        SimulationEngine.laneY - half,
        SimulationEngine.westX,
        SimulationEngine.laneY + half,
      ),
      Rect.fromLTRB(
        SimulationEngine.turnAwayX - half,
        0,
        SimulationEngine.turnAwayX + half,
        SimulationEngine.laneY,
      ),
      // Main lane, north and south aisles.
      Rect.fromLTRB(
        SimulationEngine.westX - half,
        SimulationEngine.laneY - 18,
        SimulationEngine.width,
        SimulationEngine.laneY + 18,
      ),
      Rect.fromLTRB(
        SimulationEngine.westX - half,
        SimulationEngine.northY - half,
        SimulationEngine.eastX + half,
        SimulationEngine.northY + half,
      ),
      Rect.fromLTRB(
        SimulationEngine.westX - half,
        SimulationEngine.southY - half,
        SimulationEngine.eastX + half,
        SimulationEngine.southY + half,
      ),
      // West and east connectors.
      Rect.fromLTRB(
        SimulationEngine.westX - half,
        SimulationEngine.northY - half,
        SimulationEngine.westX + half,
        SimulationEngine.southY + half,
      ),
      Rect.fromLTRB(
        SimulationEngine.eastX - half,
        SimulationEngine.northY - half,
        SimulationEngine.eastX + half,
        SimulationEngine.southY + half,
      ),
    ];
    for (final road in roads) {
      canvas.drawRect(road, paint);
    }
    _dashes(
      canvas,
      const Offset(SimulationEngine.westX + 16, SimulationEngine.laneY),
      const Offset(SimulationEngine.eastX - 20, SimulationEngine.laneY),
    );
    _arrow(canvas, const Offset(700, SimulationEngine.northY), 0);
    _arrow(canvas, const Offset(700, SimulationEngine.southY), 0);
    _arrow(canvas, const Offset(SimulationEngine.westX, 155), -math.pi / 2);
    _arrow(canvas, const Offset(SimulationEngine.westX, 265), math.pi / 2);
    _arrow(canvas, const Offset(SimulationEngine.eastX, 155), math.pi / 2);
    _arrow(canvas, const Offset(SimulationEngine.eastX, 265), -math.pi / 2);
  }

  void _bay(Canvas canvas, BayOffer bay) {
    final rect = SimulationEngine.viewBay(bay.stored);
    final parked = vehicles.any(
      (item) =>
          item.slotCode == bay.code &&
          item.motion == SimMotion.parked &&
          item.parkRecorded,
    );
    final held = vehicles.any(
      (item) =>
          item.slotCode == bay.code &&
          item.serverAccepted &&
          !item.exitRecorded &&
          item.motion != SimMotion.rejected,
    );
    final color = bay.maintenance
        ? AppColors.offline
        : parked || bay.occupied
        ? AppColors.occupied
        : held || bay.reserved
        ? AppColors.reserved
        : AppColors.available;
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()..color = color.withValues(alpha: 0.32),
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(6)),
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2,
    );
    final road = SimulationEngine.roadFor(bay.stored);
    final labelAt = road < rect.center.dy
        ? rect.bottomCenter - const Offset(0, 9)
        : rect.topCenter + const Offset(0, 9);
    _label(canvas, bay.code, labelAt, 13);
    final sensor = sensors[bay.code];
    final dot = sensor == SimSensor.sensorError
        ? AppColors.offline
        : parked || bay.occupied
        ? AppColors.occupied
        : sensor == SimSensor.vehicleDetected || sensor == SimSensor.occupied
        ? AppColors.reserved
        : AppColors.available;
    canvas.drawCircle(
      rect.topRight + const Offset(-7, 7),
      3.5,
      Paint()..color = dot,
    );
  }

  void _dashes(Canvas canvas, Offset from, Offset to) {
    final paint = Paint()
      ..color = AppColors.surface.withValues(alpha: 0.4)
      ..strokeWidth = 2;
    final delta = to - from;
    final steps = (delta.distance / 16).floor();
    for (var index = 0; index < steps; index += 2) {
      canvas.drawLine(
        from + delta * (index / steps),
        from + delta * ((index + 1) / steps),
        paint,
      );
    }
  }

  void _arrow(Canvas canvas, Offset at, double angle) {
    canvas.save();
    canvas.translate(at.dx, at.dy);
    canvas.rotate(angle);
    final path = Path()
      ..moveTo(6, 0)
      ..lineTo(-4, -5)
      ..lineTo(-4, 5)
      ..close();
    canvas.drawPath(
      path,
      Paint()..color = AppColors.surface.withValues(alpha: 0.35),
    );
    canvas.restore();
  }

  double _gatePosition(double open) =>
      reduceMotion ? (open >= 1 ? 1 : 0) : open;

  void _vehicle(
    Canvas canvas,
    SimVehicle vehicle,
    Offset position,
    double angle,
  ) {
    canvas.save();
    canvas.translate(position.dx, position.dy);
    canvas.rotate(angle);
    final body = Rect.fromCenter(
      center: Offset.zero,
      width: vehicle.bike ? 20 : 28,
      height: vehicle.bike ? 10 : 14,
    );
    final color = switch (vehicle.motion) {
      SimMotion.rejected => AppColors.occupied,
      SimMotion.verifying => AppColors.reserved,
      _ => VehicleArt.colorFor(vehicle.plate),
    };
    VehicleArt.topAt(
      canvas,
      Offset.zero,
      0,
      length: vehicle.bike ? 20 : 28,
      breadth: vehicle.bike ? 10 : 14,
      body: color,
      bike: vehicle.bike,
    );
    if (vehicle.id == selectedId) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(body.inflate(3), const Radius.circular(5)),
        Paint()
          ..color = AppColors.reserved
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2,
      );
    }
    canvas.restore();
  }

  void _gate(Canvas canvas, Offset hinge, double open) {
    canvas.save();
    canvas.translate(hinge.dx, hinge.dy);
    canvas.rotate(-open * math.pi / 2);
    canvas.drawLine(
      Offset.zero,
      const Offset(0, 36),
      Paint()
        ..color = open >= 1 ? AppColors.available : AppColors.occupied
        ..strokeWidth = 3,
    );
    canvas.restore();
  }

  void _label(Canvas canvas, String text, Offset at, double size) {
    final painter = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: AppColors.surface,
          fontSize: size,
          fontWeight: FontWeight.w700,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(canvas, at - Offset(painter.width / 2, painter.height / 2));
    painter.dispose();
  }

  @override
  bool shouldRepaint(covariant SimulationPainter oldDelegate) => true;
}
