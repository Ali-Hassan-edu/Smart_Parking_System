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

final liveSessionsProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  return SupabaseGateway.guard(() async {
    final rows = await SupabaseGateway.requireClient()
        .from('parking_sessions')
        .select('id, phase, slot_id, user_id')
        .neq('phase', 'completed');
    return [for (final row in rows as List) Map<String, dynamic>.from(row as Map)];
  });
});

final liveBookingMarksProvider = FutureProvider<List<Map<String, dynamic>>>((ref) async {
  ref.watch(authSessionControllerProvider);
  ref.watch(liveRevisionProvider);
  return SupabaseGateway.guard(() async {
    final rows = await SupabaseGateway.requireClient()
        .from('bookings')
        .select('id, status, slot_id')
        .eq('status', 'confirmed');
    return [for (final row in rows as List) Map<String, dynamic>.from(row as Map)];
  });
});

class LiveFleetMap extends ConsumerWidget {
  const LiveFleetMap({this.staffView = false, super.key});

  final bool staffView;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final live = ref.watch(supabaseLiveSyncProvider);
    final facilities = ref.watch(facilitiesProvider);
    final facility = facilities.asData?.value.where((item) => item.isActive).firstOrNull;
    final slots = facility == null ? const AsyncValue<List<ParkingSlot>>.data([]) : ref.watch(facilitySlotsProvider(facility.id));
    final sessions = ref.watch(liveSessionsProvider);
    final waiting = ref.watch(liveBookingMarksProvider);
    final slotItems = slots.asData?.value ?? const <ParkingSlot>[];
    final fleet = _fleet(slotItems, sessions.asData?.value ?? const [], waiting.asData?.value ?? const []);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(facility?.name ?? 'Parking yard', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18)),
        Text(
          live == 'subscribed' ? 'Live' : 'Waiting for live updates',
          style: const TextStyle(color: AppColors.secondaryText),
        ),
        const SizedBox(height: 8),
        AspectRatio(
          aspectRatio: 520 / 280,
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
              entryOpen: fleet.any((item) => item.at.dx > 78 && item.at.dx < 160) ? 1 : 0,
              exitOpen: 0,
              route: const [],
              showSensors: true,
              fleet: fleet,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          staffView
              ? '${fleet.length} vehicles on the yard. Names and plates stay off this map.'
              : 'This yard shows only your vehicle and your booking.',
          style: const TextStyle(color: AppColors.secondaryText, height: 1.35),
        ),
      ],
    );
  }

  List<FleetMark> _fleet(
    List<ParkingSlot> slots,
    List<Map<String, dynamic>> sessions,
    List<Map<String, dynamic>> waiting,
  ) {
    final marks = <FleetMark>[];
    final parkedSlots = <String>{};
    for (final session in sessions) {
      final slot = slots.where((item) => item.id == session['slot_id']).firstOrNull;
      final phase = '${session['phase']}';
      parkedSlots.add('${session['slot_id']}');
      if (phase == 'parked' && slot != null) {
        marks.add(FleetMark(at: _center(slot), bike: slot.type == SlotType.motorcycle));
      } else if (phase == 'exiting') {
        marks.add(FleetMark(at: const Offset(430, 142), bike: slot?.type == SlotType.motorcycle));
      } else {
        marks.add(FleetMark(at: Offset(52 + marks.length * 18, 142), bike: slot?.type == SlotType.motorcycle));
      }
    }
    var queue = 0;
    for (final booking in waiting) {
      final slotId = '${booking['slot_id']}';
      if (parkedSlots.contains(slotId)) {
        continue;
      }
      final slot = slots.where((item) => item.id == slotId).firstOrNull;
      marks.add(FleetMark(at: Offset(36, 168 + queue * 14), bike: slot?.type == SlotType.motorcycle));
      queue += 1;
    }
    return marks;
  }

  Offset _center(ParkingSlot slot) {
    final x = slot.x == 0 ? 40.0 : slot.x;
    final y = slot.y == 0 ? 40.0 : slot.y;
    final w = slot.width == 0 ? 80.0 : slot.width;
    final h = slot.height == 0 ? 48.0 : slot.height;
    return Offset(x + w / 2, y + h / 2);
  }
}
