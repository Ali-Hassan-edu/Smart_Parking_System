import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminReservationDetailsScreen extends StatefulWidget {
  const AdminReservationDetailsScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  State<AdminReservationDetailsScreen> createState() => _AdminReservationDetailsScreenState();
}

class _AdminReservationDetailsScreenState extends State<AdminReservationDetailsScreen> {
  late Future<Map<String, dynamic>?> _future;
  String? _message;

  @override
  void initState() {
    super.initState();
    _future = widget.bookingId == null ? Future.value(null) : staffOne('bookings', widget.bookingId!);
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
        content: const Text('Only a confirmed reservation can be cancelled. A checked-in session stays on its bay.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Keep')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Cancel reservation')),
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Reservation details')),
      body: FutureBuilder<Map<String, dynamic>?>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final row = snapshot.data;
          if (row == null) {
            return Center(child: Text(snapshot.hasError ? '${snapshot.error}' : 'Reservation not found.'));
          }
          final timeline = [
            'Created ${row['created_at']}',
            'Arrival ${row['scheduled_arrival_at']}',
            'Hold until ${row['hold_deadline']}',
            'Departure ${row['scheduled_departure_at']}',
            'Updated ${row['updated_at']}',
          ];
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('${row['reference_code']}', style: Theme.of(context).textTheme.headlineSmall),
              Text('Status ${row['status']}'),
              Text('Estimate PKR ${((row['estimated_amount_minor'] as num?) ?? 0) / 100}'),
              const SizedBox(height: AppSpacing.md),
              const Text('Timeline', style: TextStyle(fontWeight: FontWeight.w700)),
              for (final item in timeline) Text(item),
              if (_message != null) Text(_message!),
              const SizedBox(height: AppSpacing.md),
              if (row['status'] == 'confirmed')
                PrimaryButton(label: 'Cancel reservation', onPressed: _cancel),
            ],
          );
        },
      ),
    );
  }
}
