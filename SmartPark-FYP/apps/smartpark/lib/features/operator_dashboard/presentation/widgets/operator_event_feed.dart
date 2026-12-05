import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/operator_dashboard/presentation/providers/operator_feed_provider.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_booking_feed.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

enum OperatorEventFilter { all, reservations, gates, sensors }

class OperatorEventFeed extends ConsumerWidget {
  const OperatorEventFeed({
    this.filter = OperatorEventFilter.all,
    this.limit = 40,
    super.key,
  });

  final OperatorEventFilter filter;
  final int limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bookingsProvider = operatorBookingsProvider(false);
    final showBookings =
        filter == OperatorEventFilter.all ||
        filter == OperatorEventFilter.reservations;
    final bookingState = showBookings ? ref.watch(bookingsProvider) : null;
    final eventState = filter == OperatorEventFilter.reservations
        ? null
        : ref.watch(operatorEventsProvider);
    final events = eventState?.valueOrNull;
    final items = <({String id, String time, Widget child})>[];
    for (final booking
        in bookingState?.valueOrNull ?? const <Map<String, dynamic>>[]) {
      items.add((
        id: 'booking-created-${booking['id']}',
        time: '${booking['created_at']}',
        child: ActivityEntry(
          title: 'Reservation created · ${booking['reference_code']}',
          detail:
              'Bay ${booking['slot_code']} · ${booking['plate']} · ${booking['facility_name']}',
          time: DateTimeUtils.presentValue(booking['created_at']),
          icon: Icons.event_available_outlined,
          status: 'Booked',
          color: AppColors.reserved,
        ),
      ));
      if (booking['status'] != 'confirmed') {
        items.add((
          id: 'booking-status-${booking['id']}',
          time: '${booking['updated_at']}',
          child: OperatorBookingEntry(booking: booking, activity: true),
        ));
      }
    }
    if (events != null) {
      if (filter != OperatorEventFilter.sensors) {
        for (final row in events.gates) {
          final outcome = '${row['outcome']}';
          final rejected = outcome.startsWith('rejected:');
          items.add((
            id: 'gate-${row['id']}',
            time: '${row['created_at']}',
            child: ActivityEntry(
              title: '${DateTimeUtils.words('${row['direction']}')} gate',
              detail: rejected
                  ? '${_facility(row)} · ${outcome.split(':').skip(1).join(':')}'
                  : _facility(row),
              time: DateTimeUtils.presentValue(row['created_at']),
              icon: Icons.door_front_door_outlined,
              status: rejected ? 'Rejected' : DateTimeUtils.words(outcome),
              color: outcome == 'authorized'
                  ? AppColors.available
                  : AppColors.occupied,
            ),
          ));
        }
      }
      if (filter != OperatorEventFilter.gates) {
        for (final row in events.sensors) {
          items.add((
            id: 'sensor-${row['id']}',
            time: '${row['occurred_at']}',
            child: ActivityEntry(
              title: '${row['device_id']}',
              detail: _facility(row),
              time: DateTimeUtils.presentValue(row['occurred_at']),
              icon: Icons.sensors,
              status: DateTimeUtils.words('${row['event_type']}'),
              color: AppColors.accent,
            ),
          ));
        }
      }
    }
    items.sort((a, b) {
      final aTime = DateTime.tryParse(a.time)?.microsecondsSinceEpoch ?? 0;
      final bTime = DateTime.tryParse(b.time)?.microsecondsSinceEpoch ?? 0;
      final order = bTime.compareTo(aTime);
      return order == 0 ? b.id.compareTo(a.id) : order;
    });
    final failed =
        bookingState?.hasError == true || eventState?.hasError == true;
    final loading =
        (bookingState?.isLoading == true && bookingState?.hasValue != true) ||
        (eventState?.isLoading == true && eventState?.hasValue != true);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (loading) const LinearProgressIndicator(),
        if (failed)
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Some activity could not be refreshed.'),
            trailing: TextButton(
              onPressed: () {
                if (bookingState?.hasError == true) {
                  ref.invalidate(bookingsProvider);
                }
                if (eventState?.hasError == true) {
                  ref.invalidate(operatorEventsProvider);
                }
              },
              child: const Text('Retry'),
            ),
          ),
        if (!loading && !failed && items.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Text('No activity in this view yet.'),
          ),
        for (final item in items.take(limit))
          KeyedSubtree(key: ValueKey(item.id), child: item.child),
      ],
    );
  }

  String _facility(Map<String, dynamic> row) {
    final facility = row['facilities'];
    return facility is Map ? '${facility['name']}' : 'Parking yard';
  }
}
