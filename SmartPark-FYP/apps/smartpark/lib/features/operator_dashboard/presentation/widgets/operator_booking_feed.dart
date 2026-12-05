import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/operator_dashboard/presentation/providers/operator_feed_provider.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

class OperatorBookingFeed extends ConsumerWidget {
  const OperatorBookingFeed({
    this.confirmedOnly = false,
    this.limit,
    super.key,
  });

  final bool confirmedOnly;
  final int? limit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = operatorBookingsProvider(confirmedOnly);
    final state = ref.watch(provider);
    final rows = state.valueOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (state.isLoading && rows == null) const LinearProgressIndicator(),
        if (state.hasError)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.cloud_off_outlined),
            title: Text(
              rows == null
                  ? 'Reservations could not be loaded.'
                  : 'Showing the last loaded reservations.',
            ),
            trailing: TextButton(
              onPressed: () => ref.invalidate(provider),
              child: const Text('Retry'),
            ),
          ),
        if (rows != null && rows.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              confirmedOnly
                  ? 'No confirmed reservations awaiting arrival.'
                  : 'New driver reservations will appear here.',
            ),
          ),
        for (final booking
            in rows?.take(limit ?? rows.length) ??
                const <Map<String, dynamic>>[])
          OperatorBookingEntry(key: ValueKey(booking['id']), booking: booking),
      ],
    );
  }
}

class OperatorBookingEntry extends StatelessWidget {
  const OperatorBookingEntry({
    required this.booking,
    this.activity = false,
    super.key,
  });

  final Map<String, dynamic> booking;
  final bool activity;

  @override
  Widget build(BuildContext context) {
    final status = '${booking['status']}';
    final color = switch (status) {
      'confirmed' => AppColors.reserved,
      'checked_in' => AppColors.accent,
      'completed' => AppColors.available,
      'cancelled' || 'expired' => AppColors.occupied,
      _ => AppColors.offline,
    };
    final name = '${booking['driver_name'] ?? ''}'.trim();
    return ActivityEntry(
      title:
          '${booking['reference_code']} · Bay ${booking['slot_code']}${booking['is_test'] == true ? ' · Test' : ''}',
      detail:
          '${name.isEmpty ? 'Driver' : name} · ${booking['plate']} · ${booking['facility_name']}',
      time: activity
          ? 'Last change ${DateTimeUtils.presentValue(booking['updated_at'])}'
          : 'Booked ${DateTimeUtils.presentValue(booking['created_at'])}  •  Arrival ${DateTimeUtils.presentValue(booking['scheduled_arrival_at'])}',
      icon: Icons.event_available_outlined,
      status: DateTimeUtils.words(status),
      color: color,
    );
  }
}
