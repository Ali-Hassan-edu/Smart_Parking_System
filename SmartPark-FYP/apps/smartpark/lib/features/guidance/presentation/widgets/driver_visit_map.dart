import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

enum VisitMotion { waiting, drivingIn, parked, drivingOut, gone }

/// Draws the driver's vehicle and moves it along the lane.
class DriverVisitMap extends StatefulWidget {
  const DriverVisitMap({
    required this.slots,
    required this.motion,
    this.slotId,
    this.reservedSlotIds = const {},
    this.play = 0,
    this.fleet = const [],
    this.onFinished,
    super.key,
  });

  final List<ParkingSlot> slots;
  final String? slotId;
  final Set<String> reservedSlotIds;
  final VisitMotion motion;
  final int play;
  final List<FleetMark> fleet;
  final VoidCallback? onFinished;

  @override
  State<DriverVisitMap> createState() => _DriverVisitMapState();
}

enum _Leg { idle, openEntry, followIn, openExit, followOut }

class _DriverVisitMapState extends State<DriverVisitMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _drive;
  _Leg _leg = _Leg.idle;
  Offset _at = const Offset(52, 142);
  double _angle = 0;
  double _entry = 0;
  double _exit = 0;
  VisitMotion _running = VisitMotion.waiting;
  var _finished = false;
  bool? _reducedMotion;

  @override
  void initState() {
    super.initState();
    _drive =
        AnimationController(
            vsync: this,
            duration: const Duration(milliseconds: 850),
          )
          ..addListener(_tick)
          ..addStatusListener(_status);
    _place(widget.motion);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduced = MediaQuery.disableAnimationsOf(context);
    if (_reducedMotion == reduced) return;
    _reducedMotion = reduced;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _running = VisitMotion.waiting;
        _leg = _Leg.idle;
        _begin(widget.motion);
      }
    });
  }

  @override
  void didUpdateWidget(DriverVisitMap oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.play != widget.play || oldWidget.slotId != widget.slotId) {
      _leg = _Leg.idle;
      _running = VisitMotion.waiting;
      _finished = false;
    }
    if (oldWidget.motion != widget.motion ||
        oldWidget.slotId != widget.slotId ||
        oldWidget.play != widget.play) {
      _begin(widget.motion);
    }
  }

  @override
  void dispose() {
    _drive.dispose();
    super.dispose();
  }

  void _place(VisitMotion motion) {
    final bay = _bay();
    _entry = 0;
    _exit = 0;
    switch (motion) {
      case VisitMotion.parked:
      case VisitMotion.drivingOut:
        _at = bay;
      case VisitMotion.gone:
        _at = YardDesign.outside;
        _exit = 1;
      case VisitMotion.waiting:
      case VisitMotion.drivingIn:
        _at = YardDesign.entry;
        _entry = 0;
        _exit = 0;
    }
  }

  void _begin(VisitMotion motion) {
    if (motion == _running && _leg != _Leg.idle) {
      return;
    }
    _running = motion;
    _finished = false;
    _place(motion);
    if (_reducedMotion == true) {
      _leg = _Leg.idle;
      _drive.stop();
      if (motion == VisitMotion.drivingIn) _at = _bay();
      if (motion == VisitMotion.drivingOut) _at = YardDesign.outside;
      if (motion == VisitMotion.drivingIn || motion == VisitMotion.drivingOut) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && widget.motion == motion && _reducedMotion == true) {
            _finish();
          }
        });
      }
      if (mounted) setState(() {});
      return;
    }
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
      } else if (_leg == _Leg.followIn || _leg == _Leg.followOut) {
        final path = _leg == _Leg.followIn ? _inbound() : _outbound();
        final next = YardDesign.pointAt(path, (t + 0.001).clamp(0, 1));
        _at = YardDesign.pointAt(path, t);
        _angle = math.atan2(next.dy - _at.dy, next.dx - _at.dx);
      }
    });
  }

  void _status(AnimationStatus status) {
    if (status != AnimationStatus.completed || _leg == _Leg.idle) {
      return;
    }
    switch (_leg) {
      case _Leg.openEntry:
        _play(_Leg.followIn);
      case _Leg.followIn:
        _leg = _Leg.idle;
        _entry = 0;
        _at = _bay();
        _finish();
      case _Leg.openExit:
        _play(_Leg.followOut);
      case _Leg.followOut:
        _leg = _Leg.idle;
        _at = YardDesign.outside;
        _finish();
      case _Leg.idle:
        break;
    }
  }

  void _play(_Leg leg) {
    _leg = leg;
    _drive.duration = const Duration(milliseconds: 4200);
    _drive.forward(from: 0);
  }

  void _finish() {
    if (_finished) {
      return;
    }
    _finished = true;
    widget.onFinished?.call();
  }

  List<Offset> _inbound() => YardDesign.approach(_bayRect());

  List<Offset> _outbound() => YardDesign.departure(_bayRect());

  Rect _bayRect() {
    final slot = widget.slots
        .where((item) => item.id == widget.slotId)
        .firstOrNull;
    if (slot == null) {
      return const Rect.fromLTWH(140, 128, 72, 52);
    }
    final x = slot.x == 0 ? 40.0 : slot.x;
    final y = slot.y == 0 ? 40.0 : slot.y;
    final w = slot.width == 0 ? 80.0 : slot.width;
    final h = slot.height == 0 ? 48.0 : slot.height;
    return Rect.fromLTWH(x, y, w, h);
  }

  Offset _bay() => _bayRect().center;

  @override
  Widget build(BuildContext context) {
    final route = widget.slotId == null
        ? const <Offset>[]
        : widget.motion == VisitMotion.drivingOut
        ? _outbound()
        : _inbound();
    return AspectRatio(
      aspectRatio: YardDesign.aspect,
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
                reserved:
                    widget.reservedSlotIds.contains(slot.id) ||
                    slot.reservationStatus.name == 'reserved',
                bike: slot.type == SlotType.motorcycle,
              ),
          ],
          vehicle: _at,
          rotation: _angle,
          showVehicle:
              widget.slotId != null &&
              (widget.motion == VisitMotion.drivingIn ||
                  widget.motion == VisitMotion.parked ||
                  widget.motion == VisitMotion.drivingOut),
          entryOpen: _entry,
          exitOpen: _exit,
          route:
              _leg == _Leg.idle &&
                  widget.motion != VisitMotion.drivingIn &&
                  widget.motion != VisitMotion.drivingOut
              ? const []
              : route,
          showSensors: true,
          vehicleIsBike:
              widget.slots
                  .where((item) => item.id == widget.slotId)
                  .firstOrNull
                  ?.type ==
              SlotType.motorcycle,
          roll: _leg == _Leg.followIn || _leg == _Leg.followOut
              ? _drive.value * 30
              : 0,
          fleet: widget.fleet,
        ),
      ),
    );
  }
}
