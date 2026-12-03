import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/domain/entities/booking.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/bookings/presentation/widgets/booking_month_calendar.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(leading: const DriverMenuButton(), title: const Text('My bookings')),
      body: bookings.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) => ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            PrimaryButton(
              label: 'Create booking',
              onPressed: () => context.go(RoutePaths.createBooking),
            ),
            const SizedBox(height: AppSpacing.md),
            for (final booking in items.where((item) => item.status == BookingStatus.confirmed || item.status == BookingStatus.checkedIn))
              _ActiveBookingCard(booking: booking),
            const SizedBox(height: AppSpacing.md),
            BookingMonthCalendar(
              bookings: items,
              onOpen: (booking) => context.go(
                RoutePaths.bookingDetails.replaceFirst(':bookingId', booking.id),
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
    final clock = '${start.year}-${start.month.toString().padLeft(2, '0')}-${start.day.toString().padLeft(2, '0')} ${start.hour.toString().padLeft(2, '0')}:${start.minute.toString().padLeft(2, '0')}';
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(booking.status == BookingStatus.checkedIn ? 'Checked in' : 'Reserved', style: const TextStyle(fontWeight: FontWeight.w800)),
          Text(clock),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              TextButton(
                onPressed: () => context.go(RoutePaths.parkingGuidance.replaceFirst(':bookingId', booking.id)),
                child: const Text('Watch live'),
              ),
              if (booking.status == BookingStatus.confirmed)
                TextButton(
                  onPressed: () async {
                    try {
                      await ref.read(cancelBookingProvider).call(booking.id);
                      ref.invalidate(myBookingsProvider);
                      ref.invalidate(facilitySlotsProvider);
                    } on ApiException catch (error) {
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
                      }
                    }
                  },
                  child: const Text('Cancel'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
