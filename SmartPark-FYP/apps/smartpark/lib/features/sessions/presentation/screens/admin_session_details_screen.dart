import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminSessionDetailsScreen extends StatelessWidget {
  const AdminSessionDetailsScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    final id = sessionId ?? '';
    return AdminRecordsWorkspace(
      section: 'Parking operations',
      title: 'Session details',
      icon: Icons.timelapse_outlined,
      description:
          'Review parking times, charges, and gate events for this session.',
      child: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: Future.wait([
          staffRows('parking_sessions', equals: {'id': id}, limit: 1),
          staffRows(
            'payments',
            equals: {'session_id': id},
            orderBy: 'created_at',
          ),
          staffRows(
            'gate_events',
            equals: {'session_id': id},
            orderBy: 'created_at',
          ),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(title: 'Loading session…');
          }
          final sessions = snapshot.data![0];
          if (sessions.isEmpty) {
            return const AdminRecordState.empty(title: 'Session not found');
          }
          final session = sessions.first;
          final ended = DateTime.tryParse('${session['ended_at'] ?? ''}');
          final scheduledEnd = DateTime.tryParse(
            '${session['billing_cutoff_at'] ?? ''}',
          );
          final overstay =
              ended != null &&
                  scheduledEnd != null &&
                  ended.isAfter(scheduledEnd)
              ? ended.difference(scheduledEnd).inMinutes
              : 0;
          final payments = snapshot.data![1];
          final events = snapshot.data![2];
          return AdminRecordSections(
            children: [
              AdminRecordEntry(
                title: 'Session phase',
                icon: Icons.schedule_outlined,
                description: overstay > 0
                    ? '$overstay ${overstay == 1 ? 'minute' : 'minutes'} past the billing cutoff.'
                    : 'No recorded time past the billing cutoff.',
                details: [AdminRecordStatus(session['phase'])],
              ),
              AdminRecordPanel(
                title: 'Timing and charges',
                child: AdminRecordFacts([
                  ('Started', adminRecordDate(session['started_at'])),
                  (
                    'Parked',
                    adminRecordDate(
                      session['parked_at'],
                      missing: 'Not parked',
                    ),
                  ),
                  (
                    'Ended',
                    adminRecordDate(session['ended_at'], missing: 'Still open'),
                  ),
                  (
                    'Billing cutoff',
                    adminRecordDate(session['billing_cutoff_at']),
                  ),
                  (
                    'Quoted charge',
                    adminRecordAmount(session['quoted_amount_minor']),
                  ),
                  (
                    'Final charge',
                    adminRecordAmount(session['final_amount_minor']),
                  ),
                ]),
              ),
              AdminRecordPanel(
                title: 'Payments',
                child: AdminRecordSections(
                  children: [
                    if (payments.isEmpty)
                      const Text('No payments recorded for this session.'),
                    for (final payment in payments)
                      AdminRecordEntry(
                        title: adminRecordAmount(payment['amount_minor']),
                        description: adminRecordDate(payment['created_at']),
                        details: [AdminRecordStatus(payment['status'])],
                      ),
                  ],
                ),
              ),
              AdminRecordPanel(
                title: 'Gate events',
                child: AdminRecordSections(
                  children: [
                    if (events.isEmpty)
                      const Text('No gate events recorded for this session.'),
                    for (final event in events)
                      AdminRecordEntry(
                        title: adminRecordLabel(event['direction']),
                        description: adminRecordDate(event['created_at']),
                        details: [AdminRecordStatus(event['outcome'])],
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
