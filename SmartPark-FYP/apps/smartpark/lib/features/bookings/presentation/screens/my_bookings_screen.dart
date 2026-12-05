import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/bookings/presentation/widgets/booking_month_calendar.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/status/booking_status_badge.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(
        leading: const DriverMenuButton(),
        title: const Text('My bookings'),
      ),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: TextButton.icon(
            onPressed: () => ref.invalidate(myBookingsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load your bookings. Retry'),
          ),
        ),
        data: (items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            PrimaryButton(
              label: 'Reserve bays',
              icon: Icons.add,
              onPressed: () => context.go(RoutePaths.createBooking),
            ),
            const SizedBox(height: AppSpacing.md),
            Text(
              'Upcoming and active visits',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: AppSpacing.sm),
            if (!items.any(
              (item) =>
                  item.status == BookingStatus.confirmed ||
                  item.status == BookingStatus.checkedIn,
            ))
              const Text('You have no upcoming or active visits.'),
            for (final booking in items.where(
              (item) =>
                  item.status == BookingStatus.confirmed ||
                  item.status == BookingStatus.checkedIn,
            ))
              _ActiveBookingCard(booking: booking),
            const SizedBox(height: AppSpacing.md),
            BookingMonthCalendar(
              bookings: items,
              onOpen: (booking) => context.go(
                RoutePaths.bookingDetails.replaceFirst(
                  ':bookingId',
                  booking.id,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActiveBookingCard extends ConsumerWidget {
  const _ActiveBookingCard({required this.booking});

  final Booking booking;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final start = booking.scheduledStart.toLocal();
    final slot = ref
        .watch(facilitySlotsProvider(booking.facilityId))
        .valueOrNull
        ?.where((item) => item.id == booking.slotId)
        .firstOrNull;
    final facility = ref
        .watch(facilitiesProvider)
        .valueOrNull
        ?.where((item) => item.id == booking.facilityId)
        .firstOrNull;
    final vehicle = ref
        .watch(myVehiclesProvider)
        .valueOrNull
        ?.where((item) => item.id == booking.vehicleId)
        .firstOrNull;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.fromLTRB(14, 14, 14, 6),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  slot == null ? 'Reserved bay' : 'Bay ${slot.code}',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              BookingStatusBadge(status: booking.status),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            [
              facility?.name ?? 'Parking facility',
              ?vehicle?.plateNumber,
            ].join(' · '),
          ),
          Text(
            DateTimeUtils.formatDayHeading(start),
            style: const TextStyle(color: AppColors.onSurface),
          ),
          Text(
            DateTimeUtils.formatRange(
              booking.scheduledStart,
              booking.scheduledEnd,
            ),
            style: const TextStyle(color: AppColors.secondaryText),
          ),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => context.push(
                  RoutePaths.parkingGuidance.replaceFirst(
                    ':bookingId',
                    booking.id,
                  ),
                ),
                child: const Text('Open visit'),
              ),
              if (booking.status == BookingStatus.confirmed)
                TextButton(
                  onPressed: () => context.push(
                    RoutePaths.qrTicket.replaceFirst(':bookingId', booking.id),
                  ),
                  child: const Text('Open gate pass'),
                ),
              TextButton(
                onPressed: () => context.push(
                  RoutePaths.bookingDetails.replaceFirst(
                    ':bookingId',
                    booking.id,
                  ),
                ),
                child: const Text('Booking details'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
