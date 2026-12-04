import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/status/booking_status_badge.dart';

class ReviewBookingScreen extends ConsumerWidget {
  const ReviewBookingScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    final facility = ref.watch(facilitiesProvider).valueOrNull?.where((item) => item.isActive).firstOrNull;
    final slots = facility == null
        ? const <ParkingSlot>[]
        : ref.watch(facilitySlotsProvider(facility.id)).valueOrNull ?? const <ParkingSlot>[];
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Booking confirmation')),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('$error')),
        data: (rows) {
          final booking = _latest(rows);
          if (booking == null) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text('No reservation is waiting for confirmation.', style: TextStyle(fontSize: 16, height: 1.4)),
                const SizedBox(height: 16),
                PrimaryButton(label: 'Choose a bay', icon: Icons.local_parking, onPressed: () => context.go(RoutePaths.driverHome)),
              ],
            );
          }
          final slot = slots.where((item) => item.id == booking.slotId).firstOrNull;
          final free = slots.where((item) => item.occupancy != OccupancyStatus.occupied).length;
          return ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text(facility?.name ?? 'SmartPark Central', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 22, color: AppColors.primary)),
              const SizedBox(height: 8),
              Text('$free of ${slots.length} bays are not occupied.', style: const TextStyle(fontSize: 16)),
              const SizedBox(height: 16),
              BookingStatusBadge(status: booking.status),
              const SizedBox(height: 12),
              Text('Bay ${slot?.code ?? 'assigned'}', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
              const SizedBox(height: 8),
              Text(DateTimeUtils.formatRange(booking.scheduledStart, booking.scheduledEnd), style: const TextStyle(fontSize: 16, height: 1.35)),
              const SizedBox(height: 8),
              const Text('The bay is reserved. No vehicle is drawn until you arrive and entry is authorized.', style: TextStyle(height: 1.4)),
              const SizedBox(height: 20),
              PrimaryButton(
                label: 'Open the pass',
                icon: Icons.qr_code_2,
                onPressed: () => context.go(RoutePaths.qrTicket.replaceFirst(':bookingId', booking.id)),
              ),
              TextButton(onPressed: () => context.go(RoutePaths.driverHome), child: const Text('Back to the bays')),
            ],
          );
        },
      ),
    );
  }

  Booking? _latest(List<Booking> rows) {
    final open = rows.where((item) => item.status == BookingStatus.confirmed || item.status == BookingStatus.checkedIn).toList();
    if (open.isEmpty) {
      return rows.isEmpty ? null : rows.first;
    }
    open.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return open.first;
  }
}
