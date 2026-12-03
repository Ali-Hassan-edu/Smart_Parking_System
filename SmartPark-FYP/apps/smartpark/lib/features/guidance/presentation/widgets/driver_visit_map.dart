import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';

enum VisitMotion { waiting, drivingIn, parked, drivingOut, gone }

/// Draws the driver's vehicle and moves it along the lane.
class DriverVisitMap extends StatefulWidget {
  const DriverVisitMap({
    required this.slots,
    required this.motion,
    this.slotId,
    this.reservedSlotIds = const {},
    this.onFinished,
    super.key,
  });

  final List<ParkingSlot> slots;
  final String? slotId;
  final Set<String> reservedSlotIds;
  final VisitMotion motion;
  final VoidCallback? onFinished;

  @override
  State<DriverVisitMap> createState() => _DriverVisitMapState();
}

enum _Leg { idle, openEntry, toLane, alignBay, intoBay, openExit, leaveBay, toExit, depart }

class _DriverVisitMapState extends State<DriverVisitMap> with TickerProviderStateMixin {
  late final AnimationController _drive;
  late final AnimationController _roll;
  _Leg _leg = _Leg.idle;
  Offset _at = const Offset(52, 142);
  double _angle = 0;
  double _entry = 0;
  double _exit = 0;
  VisitMotion _running = VisitMotion.waiting;
  VisitMotion? _done;
  var _finished = false;

  @override
  void initState() {
    super.initState();
    _drive = AnimationController(vsync: this, duration: const Duration(milliseconds: 850))
      ..addListener(_tick)
      ..addStatusListener(_status);
    _roll = AnimationController(vsync: this, duration: const Duration(milliseconds: 420))
      ..addListener(() {
        if (mounted) {
          setState(() {});
        }
      })
      ..repeat();
    _place(widget.motion);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _begin(widget.motion);
      }
    });
  }

  @override
  void didUpdateWidget(DriverVisitMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.motion != widget.motion || oldWidget.slotId != widget.slotId) {
      _begin(widget.motion);
    }
  }

  @override
  void dispose() {
    _drive.dispose();
    _roll.dispose();
    super.dispose();
  }

  void _place(VisitMotion motion) {
    final bay = _bay();
    switch (motion) {
      case VisitMotion.parked:
      case VisitMotion.drivingOut:
        _at = bay;
      case VisitMotion.gone:
        _at = const Offset(520, 142);
        _exit = 1;
      case VisitMotion.waiting:
      case VisitMotion.drivingIn:
        _at = const Offset(52, 142);
        _entry = 0;
        _exit = 0;
    }
  }

  void _begin(VisitMotion motion) {
    if (_done == motion || (motion == _running && _leg != _Leg.idle)) {
      return;
    }
    _running = motion;
    _finished = false;
    _place(motion);
    switch (motion) {
      case VisitMotion.drivingIn:
        _leg = _Leg.openEntry;
        _drive.duration = const Duration(milliseconds: 650);
        _drive.forward(from: 0);
      case VisitMotion.drivingOut:
        _leg = _Leg.openExit;
        _drive.duration = const Duration(milliseconds: 650);
        _drive.forward(from: 0);
      case VisitMotion.waiting:
      case VisitMotion.parked:
      case VisitMotion.gone:
        _leg = _Leg.idle;
        _drive.stop();
        if (mounted) {
          setState(() {});
        }
    }
  }

  void _tick() {
    final t = _drive.value;
    setState(() {
      if (_leg == _Leg.openEntry) {
        _entry = t;
      } else if (_leg == _Leg.openExit) {
        _exit = t;
      } else if (_leg != _Leg.idle) {
        final path = _path(_leg);
        _at = Offset.lerp(path.$1, path.$2, t)!;
        _angle = math.atan2(path.$2.dy - path.$1.dy, path.$2.dx - path.$1.dx);
      }
    });
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.completed || _leg == _Leg.idle) {
      return;
    }
    switch (_leg) {
      case _Leg.openEntry:
        _play(_Leg.toLane);
      case _Leg.toLane:
        _play(_Leg.alignBay);
      case _Leg.alignBay:
        _play(_Leg.intoBay);
      case _Leg.intoBay:
        _leg = _Leg.idle;
        _entry = 0;
        _at = _bay();
        _finish();
      case _Leg.openExit:
        _play(_Leg.leaveBay);
      case _Leg.leaveBay:
        _play(_Leg.toExit);
      case _Leg.toExit:
        _play(_Leg.depart);
      case _Leg.depart:
        _leg = _Leg.idle;
        _at = const Offset(520, 142);
        _finish();
      case _Leg.idle:
        break;
    }
  }

  void _play(_Leg leg) {
    _leg = leg;
    _drive.duration = Duration(milliseconds: leg == _Leg.intoBay || leg == _Leg.leaveBay ? 1100 : 1400);
    _drive.forward(from: 0);
  }

  void _finish() {
    if (_finished) {
      return;
    }
    _finished = true;
    _done = _running;
    widget.onFinished?.call();
  }

  (Offset, Offset) _path(_Leg leg) {
    final bay = _bay();
    return switch (leg) {
      _Leg.toLane => (const Offset(52, 142), const Offset(130, 142)),
      _Leg.alignBay => (const Offset(130, 142), Offset(bay.dx, 142)),
      _Leg.intoBay => (Offset(bay.dx, 142), bay),
      _Leg.leaveBay => (bay, Offset(bay.dx, 142)),
      _Leg.toExit => (Offset(bay.dx, 142), const Offset(400, 142)),
      _Leg.depart => (const Offset(400, 142), const Offset(520, 142)),
      _ => (_at, _at),
    };
  }

  Offset _bay() {
    final slot = widget.slots.where((item) => item.id == widget.slotId).firstOrNull;
    if (slot == null) {
      return const Offset(180, 64);
    }
    final x = slot.x == 0 ? 40.0 : slot.x;
    final y = slot.y == 0 ? 40.0 : slot.y;
    final w = slot.width == 0 ? 80.0 : slot.width;
    final h = slot.height == 0 ? 48.0 : slot.height;
    return Offset(x + w / 2, y + h / 2);
  }

  @override
  Widget build(BuildContext context) {
    final moving = _leg != _Leg.idle || widget.motion == VisitMotion.waiting;
    final creep = widget.motion == VisitMotion.waiting && _leg == _Leg.idle
        ? Offset(8 * math.sin(_roll.value * math.pi * 2), 0)
        : Offset.zero;
    final bay = _bay();
    final route = widget.slotId == null
        ? const <Offset>[]
        : widget.motion == VisitMotion.drivingOut
            ? [bay, Offset(bay.dx, 142), const Offset(400, 142), const Offset(500, 142)]
            : [const Offset(52, 142), const Offset(130, 142), Offset(bay.dx, 142), bay];
    return AspectRatio(
      aspectRatio: 520 / 280,
      child: CustomPaint(
        painter: TwinPainter(
          bays: [
            for (final slot in widget.slots)
              TwinBay(
                code: slot.code,
                rect: Rect.fromLTWH(
                  slot.x == 0 ? 40 : slot.x,
                  slot.y == 0 ? 40 : slot.y,
                  slot.width == 0 ? 80 : slot.width,
                  slot.height == 0 ? 48 : slot.height,
                ),
                occupied: slot.occupancy == OccupancyStatus.occupied,
                reserved: widget.reservedSlotIds.contains(slot.id) || slot.reservationStatus.name == 'reserved',
                bike: slot.type == SlotType.motorcycle,
              ),
          ],
          vehicle: _at + creep,
          rotation: _angle,
          showVehicle: widget.slotId != null && widget.motion != VisitMotion.gone,
          entryOpen: _entry,
          exitOpen: _exit,
          route: _leg == _Leg.idle && widget.motion != VisitMotion.drivingIn && widget.motion != VisitMotion.drivingOut
              ? const []
              : route,
          showSensors: true,
          vehicleIsBike: widget.slots.where((item) => item.id == widget.slotId).firstOrNull?.type == SlotType.motorcycle,
          roll: moving ? _roll.value * 3 : 0,
        ),
      ),
    );
  }
}
