import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/status/booking_status_badge.dart';

class BookingDetailsScreen extends ConsumerStatefulWidget {
  const BookingDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  ConsumerState<BookingDetailsScreen> createState() =>
      _BookingDetailsScreenState();
}

class _BookingDetailsScreenState extends ConsumerState<BookingDetailsScreen> {
  late Future<Map<String, dynamic>> _future;
  bool _cancelling = false;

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
    if (id == null || _cancelling) {
      return;
    }
    setState(() => _cancelling = true);
    try {
      await ref.read(cancelBookingProvider).call(id);
      if (!mounted) return;
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      setState(() => _future = _load());
    } on ApiException catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(error.message)));
      }
    } finally {
      if (mounted) setState(() => _cancelling = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Booking details'),
      ),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(
              child: TextButton.icon(
                onPressed: () => setState(() => _future = _load()),
                icon: const Icon(Icons.refresh),
                label: const Text('Could not load booking details. Retry'),
              ),
            );
          }
          final row = snapshot.data!;
          final status = BookingStatus.values
              .where(
                (item) =>
                    item.name ==
                    (row['status'] == 'checked_in'
                        ? 'checkedIn'
                        : row['status']),
              )
              .firstOrNull;
          final reserved = status == BookingStatus.confirmed;
          final slot = ref
              .watch(facilitySlotsProvider('${row['facility_id']}'))
              .valueOrNull
              ?.where((item) => item.id == row['slot_id'])
              .firstOrNull;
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
                    if (status != null) BookingStatusBadge(status: status),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      slot == null ? 'Parking reservation' : 'Bay ${slot.code}',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    Text('Reference ${row['reference_code']}'),
                    const SizedBox(height: AppSpacing.sm),
                    _dateLine('Arrival', row['scheduled_arrival_at']),
                    _dateLine(
                      'Scheduled departure',
                      row['scheduled_departure_at'],
                    ),
                    if (reserved)
                      _dateLine('Gate pass held until', row['hold_deadline']),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Estimate PKR ${(((row['estimated_amount_minor'] as num?) ?? 0) / 100).toStringAsFixed(2)}',
                      style: const TextStyle(fontWeight: FontWeight.w800),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (reserved ||
                  status == BookingStatus.checkedIn ||
                  status == BookingStatus.completed)
                PrimaryButton(
                  label: status == BookingStatus.completed
                      ? 'View visit and receipt'
                      : 'Open visit',
                  onPressed: () => context.push(
                    RoutePaths.parkingGuidance.replaceFirst(
                      ':bookingId',
                      '${row['id']}',
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              if (reserved)
                PrimaryButton(
                  label: 'Open gate pass',
                  onPressed: () => context.push(
                    RoutePaths.qrTicket.replaceFirst(
                      ':bookingId',
                      '${row['id']}',
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              if (reserved)
                OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.occupied,
                  ),
                  onPressed: _cancelling
                      ? null
                      : () async {
                          final confirmed = await showModalBottomSheet<bool>(
                            context: context,
                            showDragHandle: true,
                            builder: (context) => SafeArea(
                              child: Padding(
                                padding: const EdgeInsets.fromLTRB(
                                  16,
                                  0,
                                  16,
                                  24,
                                ),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Cancel reservation?',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.headlineSmall,
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Reference ${row['reference_code']}'),
                                    const Text(
                                      'The bay is released if the server accepts the cancellation. A checked-in session cannot be cancelled here.',
                                    ),
                                    const SizedBox(height: 16),
                                    Wrap(
                                      spacing: 8,
                                      runSpacing: 8,
                                      children: [
                                        OutlinedButton(
                                          onPressed: () =>
                                              Navigator.pop(context, false),
                                          child: const Text('Keep reservation'),
                                        ),
                                        FilledButton(
                                          onPressed: () =>
                                              Navigator.pop(context, true),
                                          child: const Text(
                                            'Confirm cancellation',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                          if (confirmed == true) {
                            await _cancel();
                          }
                        },
                  child: Text(
                    _cancelling ? 'Cancelling…' : 'Cancel reservation',
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _dateLine(String label, Object? value) {
    final time = DateTime.tryParse('$value');
    return Text(
      time == null
          ? '$label: unavailable'
          : '$label: ${DateTimeUtils.formatDate(time)} · ${DateTimeUtils.formatTime(time)}',
    );
  }
}
