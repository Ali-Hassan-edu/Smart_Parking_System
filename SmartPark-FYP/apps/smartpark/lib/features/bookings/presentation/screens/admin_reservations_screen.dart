import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminReservationsScreen extends StatefulWidget {
  const AdminReservationsScreen({super.key});

  @override
  State<AdminReservationsScreen> createState() =>
      _AdminReservationsScreenState();
}

class _AdminReservationsScreenState extends State<AdminReservationsScreen> {
  final _search = TextEditingController();
  String _status = 'all';
  DateTime? _day;
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = staffRows(
      'bookings',
      columns:
          'id, reference_code, status, scheduled_arrival_at, estimated_amount_minor, created_at',
      orderBy: 'created_at',
      limit: 200,
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Parking operations',
      title: 'Reservations',
      icon: Icons.event_note_outlined,
      description: 'Find reservations by reference, arrival date, or status.',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(
                    title: 'Loading reservations…',
                  );
          }
          final query = _search.text.trim().toLowerCase();
          final rows = snapshot.data!.where((row) {
            if (_status != 'all' && row['status'] != _status) {
              return false;
            }
            if (_day != null) {
              final arrival = DateTime.tryParse(
                '${row['scheduled_arrival_at']}',
              )?.toLocal();
              if (arrival == null ||
                  arrival.year != _day!.year ||
                  arrival.month != _day!.month ||
                  arrival.day != _day!.day) {
                return false;
              }
            }
            if (query.isEmpty) {
              return true;
            }
            return '${row['reference_code']}'.toLowerCase().contains(query);
          }).toList();
          return AdminRecordSections(
            children: [
              AdminRecordPanel(
                title: 'Filter reservations',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.sm,
                  children: [
                    Align(
                      alignment: AlignmentDirectional.centerStart,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: TextField(
                          controller: _search,
                          decoration: const InputDecoration(
                            labelText: 'Search reference',
                            prefixIcon: Icon(Icons.search),
                          ),
                          onChanged: (_) => setState(() {}),
                        ),
                      ),
                    ),
                    AdminRecordFilters(
                      values: const [
                        'all',
                        'confirmed',
                        'checked_in',
                        'completed',
                        'cancelled',
                        'expired',
                      ],
                      selected: _status,
                      onChanged: (status) => setState(() => _status = status),
                      trailing: [
                        ActionChip(
                          avatar: const Icon(Icons.calendar_today_outlined),
                          label: Text(
                            _day == null
                                ? 'Any date'
                                : DateTimeUtils.formatDate(_day!),
                          ),
                          onPressed: () async {
                            final picked = await showDatePicker(
                              context: context,
                              firstDate: DateTime.now().subtract(
                                const Duration(days: 365),
                              ),
                              lastDate: DateTime.now().add(
                                const Duration(days: 365),
                              ),
                            );
                            if (mounted) setState(() => _day = picked);
                          },
                        ),
                        if (_day != null)
                          ActionChip(
                            label: const Text('Clear date'),
                            onPressed: () => setState(() => _day = null),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              Text(
                '${rows.length} ${rows.length == 1 ? 'reservation' : 'reservations'}',
                style: Theme.of(context).textTheme.titleSmall,
              ),
              if (rows.isEmpty)
                const AdminRecordState.empty(
                  title: 'No matching reservations',
                  message:
                      'Try a different reference, status, or arrival date.',
                ),
              for (final row in rows)
                AdminRecordEntry(
                  key: ValueKey(row['id']),
                  icon: Icons.confirmation_number_outlined,
                  title: '${row['reference_code'] ?? 'Reservation'}',
                  description:
                      'Arrival: ${adminRecordDate(row['scheduled_arrival_at'])}',
                  details: [
                    AdminRecordStatus(row['status']),
                    Text(
                      'Estimate: ${adminRecordAmount(row['estimated_amount_minor'])}',
                    ),
                  ],
                  onTap: () => context.go(
                    RoutePaths.adminReservationDetails.replaceFirst(
                      ':bookingId',
                      '${row['id']}',
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
