import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminReservationDetailsScreen extends StatefulWidget {
  const AdminReservationDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  State<AdminReservationDetailsScreen> createState() =>
      _AdminReservationDetailsScreenState();
}

class _AdminReservationDetailsScreenState
    extends State<AdminReservationDetailsScreen> {
  late Future<Map<String, dynamic>?> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = widget.bookingId == null
        ? Future.value(null)
        : staffOne('bookings', widget.bookingId!);
  }

  Future<void> _cancel() async {
    final id = widget.bookingId;
    if (id == null) {
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cancel reservation?'),
        content: const Text(
          'Only a confirmed reservation can be cancelled. A checked-in session stays on its bay.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Keep'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Cancel reservation'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    try {
      await const StaffOperations().cancelBooking(id);
      setState(() {
        _message = 'Reservation cancelled.';
        _future = staffOne('bookings', id);
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return AdminRecordsWorkspace(
      section: 'Parking operations',
      title: 'Reservation details',
      icon: Icons.confirmation_number_outlined,
      description:
          'Review the booking window, estimated charge, and reservation history.',
      child: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminRecordState.loading(
              title: 'Loading reservation…',
            );
          }
          final row = snapshot.data;
          if (row == null) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.empty(title: 'Reservation not found');
          }
          final timeline = [
            ('Created', adminRecordDate(row['created_at'])),
            ('Scheduled arrival', adminRecordDate(row['scheduled_arrival_at'])),
            ('Hold ends', adminRecordDate(row['hold_deadline'])),
            (
              'Scheduled departure',
              adminRecordDate(row['scheduled_departure_at']),
            ),
            ('Last updated', adminRecordDate(row['updated_at'])),
          ];
          return AdminRecordSections(
            children: [
              AdminRecordEntry(
                title: '${row['reference_code'] ?? 'Reservation'}',
                icon: Icons.bookmark_border,
                description:
                    'Estimated charge: ${adminRecordAmount(row['estimated_amount_minor'])}',
                details: [AdminRecordStatus(row['status'])],
              ),
              AdminRecordPanel(
                title: 'Reservation timeline',
                child: AdminRecordFacts(timeline),
              ),
              if (_message != null || row['status'] == 'confirmed')
                AdminRecordPanel(
                  title: 'Reservation actions',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: AppSpacing.sm,
                    children: [
                      if (_message != null)
                        Semantics(liveRegion: true, child: Text(_message!)),
                      if (row['status'] == 'confirmed')
                        OutlinedButton.icon(
                          onPressed: _cancel,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: colors.error,
                          ),
                          icon: const Icon(Icons.event_busy_outlined),
                          label: const Text('Cancel reservation'),
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
