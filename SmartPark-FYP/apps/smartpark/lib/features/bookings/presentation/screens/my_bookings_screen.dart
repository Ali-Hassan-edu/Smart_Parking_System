import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class MyBookingsScreen extends ConsumerWidget {
  const MyBookingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookings = ref.watch(myBookingsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('My bookings')),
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
            if (items.isEmpty) const Text('No bookings yet.'),
            for (final booking in items)
              ListTile(
                title: Text(booking.status.name),
                subtitle: Text(
                  '${booking.scheduledStart.toLocal()} – ${booking.scheduledEnd.toLocal()}',
                ),
                trailing: booking.status == BookingStatus.confirmed
                    ? TextButton(
                        onPressed: () async {
                          try {
                            await ref
                                .read(cancelBookingProvider)
                                .call(booking.id);
                            ref.invalidate(myBookingsProvider);
                          } on ApiException catch (error) {
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text(error.message)),
                              );
                            }
                          }
                        },
                        child: const Text('Cancel'),
                      )
                    : null,
                onTap: () => context.go(
                  RoutePaths.qrTicket.replaceFirst(':bookingId', booking.id),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
