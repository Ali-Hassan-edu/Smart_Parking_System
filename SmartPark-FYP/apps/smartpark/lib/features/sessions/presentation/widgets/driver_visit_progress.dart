import 'package:flutter/material.dart';
import 'package:smartpark/features/sessions/presentation/providers/driver_visit_provider.dart';

class DriverVisitProgress extends StatelessWidget {
  const DriverVisitProgress({required this.stage, super.key});

  final DriverVisitStage stage;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (step, title, detail) = switch (stage) {
      DriverVisitStage.reserved => (
        1,
        'Present your pass',
        'Use “I’m here” at the entry gate.',
      ),
      DriverVisitStage.atGate => (
        1,
        'Waiting for the gate operator',
        'Your pass was presented. The operator must approve entry.',
      ),
      DriverVisitStage.arriving => (
        2,
        'Waiting for bay sensor confirmation',
        'Entry is approved. The operator’s yard must finish parking the vehicle and report it occupied before checkout. If this does not update, ask the operator to check the yard.',
      ),
      DriverVisitStage.parked => (
        3,
        'Ready for checkout',
        'Parking is confirmed. Review the fee and pay with the demo wallet.',
      ),
      DriverVisitStage.paid => (
        4,
        'Payment confirmed',
        'Select “Leave parking” to request exit authorization.',
      ),
      DriverVisitStage.exiting => (
        5,
        'Exit authorized; waiting for the bay to clear',
        'The operator’s yard must confirm the bay is empty. The receipt is issued only after that confirmation.',
      ),
      DriverVisitStage.completed => (
        5,
        'Parking completed',
        'The bay is clear and the visit is in your parking history.',
      ),
      DriverVisitStage.unknown => (
        0,
        'Visit status unavailable',
        'Refresh the status before trying another action.',
      ),
    };
    return Semantics(
      liveRegion: true,
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (step > 0) ...[
                Text('Visit progress · $step of 5', style: theme.textTheme.labelLarge),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: stage == DriverVisitStage.completed ? 1 : (step - 1) / 5,
                  semanticsLabel: 'Visit progress',
                ),
                const SizedBox(height: 12),
              ],
              Text(title, style: theme.textTheme.titleMedium),
              const SizedBox(height: 4),
              Text(detail),
            ],
          ),
        ),
      ),
    );
  }
}
