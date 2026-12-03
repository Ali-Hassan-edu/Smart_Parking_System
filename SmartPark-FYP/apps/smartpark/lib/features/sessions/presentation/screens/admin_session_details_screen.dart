import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminSessionDetailsScreen extends StatelessWidget {
  const AdminSessionDetailsScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    final id = sessionId ?? '';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Session details')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: Future.wait([
          staffRows('parking_sessions', equals: {'id': id}, limit: 1),
          staffRows('payments', equals: {'session_id': id}, orderBy: 'created_at'),
          staffRows('gate_events', equals: {'session_id': id}, orderBy: 'created_at'),
        ]),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? Center(child: Text('${snapshot.error}'))
                : const Center(child: CircularProgressIndicator());
          }
          final sessions = snapshot.data![0];
          if (sessions.isEmpty) {
            return const Center(child: Text('Session not found.'));
          }
          final session = sessions.first;
          final ended = DateTime.tryParse('${session['ended_at'] ?? ''}');
          final scheduledEnd = DateTime.tryParse('${session['billing_cutoff_at'] ?? ''}');
          final overstay = ended != null && scheduledEnd != null && ended.isAfter(scheduledEnd)
              ? ended.difference(scheduledEnd).inMinutes
              : 0;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('Phase ${session['phase']}', style: Theme.of(context).textTheme.titleLarge),
              Text('Started ${session['started_at']}'),
              Text('Parked ${session['parked_at'] ?? 'not parked'}'),
              Text('Ended ${session['ended_at'] ?? 'still open'}'),
              Text('Quoted PKR ${((session['quoted_amount_minor'] as num?) ?? 0) / 100}'),
              Text('Final PKR ${((session['final_amount_minor'] as num?) ?? 0) / 100}'),
              Text(overstay > 0 ? 'Past the frozen billing cutoff by $overstay minutes.' : 'No time past the frozen billing cutoff.'),
              const SizedBox(height: AppSpacing.md),
              const Text('Payments', style: TextStyle(fontWeight: FontWeight.w700)),
              if (snapshot.data![1].isEmpty) const Text('No payment row for this session.'),
              for (final payment in snapshot.data![1])
                ListTile(
                  title: Text('${payment['status']} · PKR ${((payment['amount_minor'] as num?) ?? 0) / 100}'),
                  subtitle: Text('${payment['created_at']}'),
                ),
              const Text('Gate events', style: TextStyle(fontWeight: FontWeight.w700)),
              if (snapshot.data![2].isEmpty) const Text('No gate events for this session.'),
              for (final event in snapshot.data![2])
                ListTile(
                  title: Text('${event['direction']} · ${event['outcome']}'),
                  subtitle: Text('${event['created_at']}'),
                ),
            ],
          );
        },
      ),
    );
  }
}