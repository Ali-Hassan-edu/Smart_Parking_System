import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/tickets/presentation/providers/parking_ticket_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingGuidanceScreen extends ConsumerStatefulWidget {
  const ParkingGuidanceScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  ConsumerState<ParkingGuidanceScreen> createState() =>
      _ParkingGuidanceScreenState();
}

class _ParkingGuidanceScreenState extends ConsumerState<ParkingGuidanceScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final id = widget.bookingId;
    final bookingState = ref.watch(myBookingsProvider);
    final visit = id == null ? null : ref.watch(visitIdForBookingProvider(id));
    final entry = id == null ? null : ref.watch(latestEntryRequestProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Your visit'),
      ),
      body: bookingState.when(
        skipLoadingOnReload: true,
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => Center(
          child: TextButton.icon(
            onPressed: () => ref.invalidate(myBookingsProvider),
            icon: const Icon(Icons.refresh),
            label: const Text('Could not load your bookings. Retry'),
          ),
        ),
        data: (items) {
          final booking = items.where((item) => item.id == id).firstOrNull;
          if (booking == null) {
            return Center(
              child: TextButton(
                onPressed: () => context.go(RoutePaths.myBookings),
                child: const Text('Booking not found. Open My bookings'),
              ),
            );
          }
          final bookingId = booking.id;
          final visitId = visit?.valueOrNull;
          final atGate = entry?.valueOrNull?['status'] == 'waiting';
          final isReserved = booking.status == BookingStatus.confirmed;
          final arrival = booking.scheduledStart;
          final facilityId = booking.facilityId;
          final target = ref
              .watch(facilitySlotsProvider(facilityId))
              .valueOrNull
              ?.where((slot) => slot.id == booking.slotId)
              .firstOrNull;
          final facility = ref
              .watch(facilitiesProvider)
              .asData
              ?.value
              .where((item) => item.id == facilityId)
              .firstOrNull;
          return Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 620),
              child: ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Text(
                    target == null
                        ? 'Your parking visit'
                        : 'Bay ${target.code}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 24,
                      color: AppColors.primary,
                      height: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(facility?.name ?? 'Parking facility'),
                  Text(
                    'Scheduled arrival: ${DateTimeUtils.formatDate(arrival)} · ${DateTimeUtils.formatTime(arrival)}',
                  ),
                  const SizedBox(height: 16),
                  if (visitId != null) ...[
                    const Text(
                      'Open this visit for live progress, payment, exit and its receipt.',
                    ),
                    const SizedBox(height: 12),
                    PrimaryButton(
                      label: 'Open parking visit',
                      icon: Icons.route_outlined,
                      onPressed: () => context.push(
                        RoutePaths.activeSession.replaceFirst(
                          ':sessionId',
                          visitId,
                        ),
                      ),
                    ),
                  ] else if (visit?.hasError == true) ...[
                    TextButton.icon(
                      onPressed: () =>
                          ref.invalidate(visitIdForBookingProvider(bookingId)),
                      icon: const Icon(Icons.refresh),
                      label: const Text('Could not check this visit. Retry'),
                    ),
                  ] else if (visit?.isLoading == true) ...[
                    const LinearProgressIndicator(),
                  ] else if (atGate) ...[
                    const Text(
                      'Your pass is in the queue. Wait for the operator to approve entry.',
                    ),
                  ] else if (isReserved) ...[
                    PrimaryButton(
                      label: 'Present gate pass',
                      icon: Icons.login,
                      isLoading: _busy,
                      onPressed: _busy ? null : () => _arrive(bookingId),
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: _busy ? null : () => _cancel(bookingId),
                      child: const Text('Cancel this booking'),
                    ),
                  ] else
                    const Text(
                      'This reservation is no longer waiting for entry.',
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Future<void> _arrive(String bookingId) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      final ticket = await ref.read(ticketProvider(bookingId).future);
      if (!mounted) return;
      final result = await ref
          .read(parkingLifecycleApiProvider)
          .presentOwnTicket(ticket.code);
      if (!mounted) return;
      ref.invalidate(latestEntryRequestProvider(bookingId));
      ref.invalidate(visitIdForBookingProvider(bookingId));
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      if (result['queued'] == true) {
        _tell('Pass verified. Wait at the barrier for the gate operator.');
      }
    } on ApiException catch (error) {
      _tell(error.message);
    } catch (_) {
      _tell(
        'Could not present the gate pass. Check your connection and retry.',
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _cancel(String bookingId) async {
    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Cancel reservation?',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 8),
            const Text(
              'The bay is released when the server accepts the cancellation.',
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context, false),
                    child: const Text('Keep it'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.pop(context, true),
                    child: const Text('Cancel it'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !mounted) {
      return;
    }
    try {
      await ref.read(cancelBookingProvider).call(bookingId);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      if (mounted) {
        context.go(RoutePaths.driverHome);
      }
    } on ApiException catch (error) {
      _tell(error.message);
    }
  }

  void _tell(String message) {
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }
}
