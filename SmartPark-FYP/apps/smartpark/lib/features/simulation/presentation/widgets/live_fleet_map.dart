import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/supabase/supabase_live_sync.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/simulation/presentation/painters/twin_painter.dart';
import 'package:smartpark/features/simulation/presentation/painters/yard_design.dart';

final liveSessionsProvider = FutureProvider<List<Map<String, dynamic>>>((
  ref,
) async {
  ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  return SupabaseGateway.guard(() async {
    final rows = await SupabaseGateway.requireClient()
        .from('parking_sessions')
        .select('id, phase, slot_id, user_id')
        .neq('phase', 'completed');
    return [
      for (final row in rows as List) Map<String, dynamic>.from(row as Map),
    ];
  });
});

class LiveFleetMap extends ConsumerStatefulWidget {
  const LiveFleetMap({this.staffView = false, this.compact = false, super.key});

  final bool staffView;
  final bool compact;

  @override
  ConsumerState<LiveFleetMap> createState() => _LiveFleetMapState();
}

class _LiveFleetMapState extends ConsumerState<LiveFleetMap>
    with SingleTickerProviderStateMixin {
  late final AnimationController _clock;
  final Map<String, DateTime> _started = {};
  bool _reduceMotion = false;
  bool _hasMovement = false;

  @override
  void initState() {
    super.initState();
    _clock =
        AnimationController(
          vsync: this,
          duration: const Duration(milliseconds: 4800),
        )..addListener(() {
          if (mounted && (!widget.compact || _hasMovement)) {
            setState(() {});
          }
        });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = widget.compact && MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      _clock.stop();
    } else if (!_clock.isAnimating) {
      _clock.repeat();
    }
  }

  @override
  void dispose() {
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final live = ref.watch(supabaseLiveSyncProvider);
    final facilities = ref.watch(facilitiesProvider);
    final facility =
        (widget.compact ? facilities.valueOrNull : facilities.asData?.value)
            ?.where((item) => item.isActive)
            .firstOrNull;
    final slots = facility == null
        ? const AsyncValue<List<ParkingSlot>>.data([])
        : ref.watch(facilitySlotsProvider(facility.id));
    final sessions = ref.watch(liveSessionsProvider);
    final slotItems =
        (widget.compact ? slots.valueOrNull : slots.asData?.value) ??
        const <ParkingSlot>[];
    final sessionRows =
        (widget.compact ? sessions.valueOrNull : sessions.asData?.value) ??
        const <Map<String, dynamic>>[];
    final fleet = _fleet(slotItems, sessionRows);
    final movingIn = sessionRows
        .where((row) => row['phase'] == 'arriving')
        .isNotEmpty;
    final movingOut = sessionRows
        .where((row) => row['phase'] == 'exiting')
        .isNotEmpty;
    _hasMovement = movingIn || movingOut;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.compact) ...[
          Text(
            facility?.name ?? 'Parking yard',
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18),
          ),
          Text(
            live == 'subscribed' ? 'Live' : 'Waiting for live updates',
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          const SizedBox(height: 8),
        ],
        AspectRatio(
          aspectRatio: YardDesign.aspect,
          child: CustomPaint(
            painter: TwinPainter(
              bays: [
                for (final slot in slotItems)
                  TwinBay(
                    code: slot.code,
                    rect: Rect.fromLTWH(
                      slot.x == 0 ? 40 : slot.x,
                      slot.y == 0 ? 40 : slot.y,
                      slot.width == 0 ? 80 : slot.width,
                      slot.height == 0 ? 48 : slot.height,
                    ),
                    occupied: slot.occupancy == OccupancyStatus.occupied,
                    reserved: slot.reservationStatus.name == 'reserved',
                    bike: slot.type == SlotType.motorcycle,
                  ),
              ],
              vehicle: Offset.zero,
              rotation: 0,
              showVehicle: false,
              entryOpen: movingIn ? 1 : 0,
              exitOpen: movingOut ? 1 : 0,
              route: _route(slotItems, sessionRows),
              showSensors: true,
              roll: !_reduceMotion && (movingIn || movingOut)
                  ? _clock.value
                  : 0,
              fleet: fleet,
            ),
          ),
        ),
        if (!widget.compact) ...[
          const SizedBox(height: 8),
          Text(
            widget.staffView
                ? '${fleet.length} authorized vehicles. A car is drawn only after entry is authorized, then it drives to the booked bay.'
                : 'Your vehicle appears here after entry is authorized, then it drives to your bay.',
            style: const TextStyle(
              color: AppColors.secondaryText,
              height: 1.35,
            ),
          ),
        ],
      ],
    );
  }

  List<Offset> _route(
    List<ParkingSlot> slots,
    List<Map<String, dynamic>> sessions,
  ) {
    for (final session in sessions) {
      final phase = '${session['phase']}';
      final slot = slots
          .where((item) => item.id == session['slot_id'])
          .firstOrNull;
      if (slot == null) {
        continue;
      }
      if (phase == 'arriving') {
        return YardDesign.approach(_rect(slot));
      }
      if (phase == 'exiting') {
        return YardDesign.departure(_rect(slot));
      }
    }
    return const [];
  }

  List<FleetMark> _fleet(
    List<ParkingSlot> slots,
    List<Map<String, dynamic>> sessions,
  ) {
    final marks = <FleetMark>[];
    for (final session in sessions) {
      final slot = slots
          .where((item) => item.id == session['slot_id'])
          .firstOrNull;
      final phase = '${session['phase']}';
      final id = '${session['id']}';
      final bike = slot?.type == SlotType.motorcycle;
      if (phase == 'parked' && slot != null) {
        marks.add(FleetMark(at: _center(slot), bike: bike));
      } else if (phase == 'exiting' && slot != null) {
        final path = YardDesign.departure(_rect(slot));
        final at = YardDesign.pointAt(path, _travel('exit-$id'));
        final ahead = YardDesign.pointAt(
          path,
          (_travel('exit-$id') + 0.02).clamp(0, 1),
        );
        marks.add(
          FleetMark(
            at: at,
            bike: bike,
            angle: math.atan2(ahead.dy - at.dy, ahead.dx - at.dx),
          ),
        );
      } else if (slot != null) {
        final path = YardDesign.approach(_rect(slot));
        final at = YardDesign.pointAt(path, _travel('in-$id'));
        final ahead = YardDesign.pointAt(
          path,
          (_travel('in-$id') + 0.02).clamp(0, 1),
        );
        marks.add(
          FleetMark(
            at: at,
            bike: bike,
            angle: math.atan2(ahead.dy - at.dy, ahead.dx - at.dx),
          ),
        );
      }
    }
    return marks;
  }

  double _travel(String id) {
    if (_reduceMotion) return 1;
    final start = _started.putIfAbsent(id, DateTime.now);
    return (DateTime.now().difference(start).inMilliseconds / 4800).clamp(
      0.0,
      1.0,
    );
  }

  Rect _rect(ParkingSlot slot) {
    return Rect.fromLTWH(
      slot.x == 0 ? 40 : slot.x,
      slot.y == 0 ? 40 : slot.y,
      slot.width == 0 ? 80 : slot.width,
      slot.height == 0 ? 48 : slot.height,
    );
  }

  Offset _center(ParkingSlot slot) => _rect(slot).center;
}
