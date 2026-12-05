import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';
import 'package:smartpark/shared/widgets/status/booking_status_badge.dart';

class ReviewBookingScreen extends ConsumerWidget {
  const ReviewBookingScreen({
    this.bookingId,
    this.bookingIds = const [],
    super.key,
  });

  final String? bookingId;
  final List<String> bookingIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    final ids = {...bookingIds, ?bookingId};
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Booking confirmation'),
      ),
      body: bookings.when(
        skipLoadingOnRefresh: ids.every(
          (id) => bookings.valueOrNull?.any((row) => row.id == id) == true,
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(
          child: TextButton(
            onPressed: () => ref.invalidate(myBookingsProvider),
            child: const Text('Could not load the reservation · Retry'),
          ),
        ),
        data: (rows) {
          final latest = ids.isEmpty ? _latest(rows) : null;
          final selected = ids.isEmpty
              ? [?latest]
              : [
                  for (final id in ids)
                    ...rows.where((booking) => booking.id == id),
                ];
          if (selected.isEmpty) {
            return ListView(
              padding: const EdgeInsets.all(24),
              children: [
                const Text(
                  'No reservation is waiting for confirmation.',
                  style: TextStyle(fontSize: 16, height: 1.4),
                ),
                const SizedBox(height: 16),
                PrimaryButton(
                  label: 'Choose a bay',
                  icon: Icons.local_parking,
                  onPressed: () => context.go(RoutePaths.driverHome),
                ),
              ],
            );
          }
          final facilities = ref.watch(facilitiesProvider).valueOrNull;
          final vehicles = ref.watch(myVehiclesProvider).valueOrNull;
          final slotsByFacility = {
            for (final id in selected.map((item) => item.facilityId).toSet())
              id:
                  ref.watch(facilitySlotsProvider(id)).valueOrNull ??
                  const <ParkingSlot>[],
          };
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(24),
                children: [
                  Text(
                    ids.length > 1
                        ? 'Your reserved bays'
                        : 'Reservation details',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Present each vehicle’s own gate pass when it arrives.',
                  ),
                  if (ids.length > selected.length)
                    TextButton(
                      onPressed: () => ref.invalidate(myBookingsProvider),
                      child: const Text(
                        'Some reservations could not be loaded. Retry',
                      ),
                    ),
                  const SizedBox(height: 12),
                  for (final booking in selected)
                    _ReservationCard(
                      booking: booking,
                      facilityName: facilities
                          ?.where((item) => item.id == booking.facilityId)
                          .firstOrNull
                          ?.name,
                      slotCode: slotsByFacility[booking.facilityId]
                          ?.where((item) => item.id == booking.slotId)
                          .firstOrNull
                          ?.code,
                      plate: vehicles
                          ?.where((item) => item.id == booking.vehicleId)
                          .firstOrNull
                          ?.plateNumber,
                    ),
                  TextButton(
                    onPressed: () => context.go(RoutePaths.myBookings),
                    child: const Text('View all bookings'),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Booking? _latest(List<Booking> rows) {
    final open = rows
        .where(
          (item) =>
              item.status == BookingStatus.confirmed ||
              item.status == BookingStatus.checkedIn,
        )
        .toList();
    if (open.isEmpty) {
      return null;
    }
    open.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return open.first;
  }
}

class _ReservationCard extends StatelessWidget {
  const _ReservationCard({
    required this.booking,
    this.facilityName,
    this.slotCode,
    this.plate,
  });

  final Booking booking;
  final String? facilityName;
  final String? slotCode;
  final String? plate;

  @override
  Widget build(BuildContext context) => ScreenEntrance(
    token: booking.id,
    child: Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            BookingStatusBadge(status: booking.status),
            const SizedBox(height: 10),
            Text(
              [
                slotCode == null ? 'Assigned bay' : 'Bay $slotCode',
                ?plate,
              ].join(' · '),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            Text(facilityName ?? 'Parking facility'),
            Text(
              '${DateTimeUtils.formatDate(booking.scheduledStart)} · ${DateTimeUtils.formatRange(booking.scheduledStart, booking.scheduledEnd)}',
            ),
            const SizedBox(height: 16),
            PrimaryButton(
              label: booking.status == BookingStatus.confirmed
                  ? 'Open gate pass'
                  : 'View booking',
              icon: booking.status == BookingStatus.confirmed
                  ? Icons.qr_code_2
                  : Icons.receipt_long_outlined,
              onPressed: () => context.push(
                (booking.status == BookingStatus.confirmed
                        ? RoutePaths.qrTicket
                        : RoutePaths.bookingDetails)
                    .replaceFirst(':bookingId', booking.id),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
