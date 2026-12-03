import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  const BookingDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  ConsumerState<BookingDetailsScreen> createState() => _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> {
  late Future<Map<String, dynamic>> _future;

  @override
  void initState() {
    super.initState();
    _future = _load();
  }

  Future<Map<String, dynamic>> _load() {
    return SupabaseGateway.guard(() async {
      final row = await SupabaseGateway.requireClient()
          .from('bookings')
          .select()
          .eq('id', widget.bookingId ?? '')
          .single();
      return Map<String, dynamic>.from(row);
    });
  }

  Future<void> _cancel() async {
    final id = widget.bookingId;
    if (id == null) {
      return;
    }
    try {
      await ref.read(cancelBookingProvider).call(id);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      setState(() => _future = _load());
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(error.message)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Booking details')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('${snapshot.error ?? 'Booking not found.'}'));
          }
          final row = snapshot.data!;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('${row['reference_code']}', style: Theme.of(context).textTheme.headlineSmall),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Status ${row['status']}'),
                    Text('Arrival ${row['scheduled_arrival_at']}'),
                    Text('Departure ${row['scheduled_departure_at']}'),
                    Text('Hold until ${row['hold_deadline']}'),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Estimate PKR ${(((row['estimated_amount_minor'] as num?) ?? 0) / 100).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Watch live',
                onPressed: () => context.go(
                  RoutePaths.parkingGuidance.replaceFirst(':bookingId', '${row['id']}'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              PrimaryButton(
                label: 'Open pass',
                onPressed: () => context.go(
                  RoutePaths.qrTicket.replaceFirst(':bookingId', '${row['id']}'),
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (row['status'] == 'confirmed')
                OutlinedButton(
                  style: OutlinedButton.styleFrom(foregroundColor: AppColors.occupied),
                  onPressed: () async {
                    final confirmed = await showModalBottomSheet<bool>(
                      context: context,
                      showDragHandle: true,
                      builder: (context) => Padding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Cancel reservation?', style: Theme.of(context).textTheme.headlineSmall),
                            const SizedBox(height: 8),
                            Text('Reference ${row['reference_code']}'),
                            const Text('The bay is released if the server accepts the cancellation. A checked-in session cannot be cancelled here.'),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(child: OutlinedButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep reservation'))),
                                const SizedBox(width: 12),
                                Expanded(child: FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Confirm cancellation'))),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                    if (confirmed == true) {
                      await _cancel();
                    }
                  },
                  child: const Text('Cancel reservation'),
                ),
            ],
          );
        },
      ),
    );
  }
}
