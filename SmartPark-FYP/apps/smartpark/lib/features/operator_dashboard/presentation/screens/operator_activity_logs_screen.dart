import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_event_feed.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorActivityLogsScreen extends StatefulWidget {
  const OperatorActivityLogsScreen({this.simulation = false, super.key});

  final bool simulation;

  @override
  State<OperatorActivityLogsScreen> createState() =>
      _OperatorActivityLogsScreenState();
}

class _OperatorActivityLogsScreenState
    extends State<OperatorActivityLogsScreen> {
  OperatorEventFilter? _filter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(widget.simulation ? 'Simulation logs' : 'Operational logs'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(
                'Activity timeline',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Latest reservation status changes, gate decisions, and sensor readings.',
              ),
              const SizedBox(height: AppSpacing.md),
              Wrap(
                spacing: 8,
                runSpacing: 4,
                children: [
                  for (final filter in OperatorEventFilter.values)
                    ChoiceChip(
                      label: Text(switch (filter) {
                        OperatorEventFilter.all => 'All',
                        OperatorEventFilter.reservations => 'Reservations',
                        OperatorEventFilter.gates => 'Gates',
                        OperatorEventFilter.sensors => 'Sensors',
                      }),
                      selected: filter == _active,
                      onSelected: (_) => setState(() => _filter = filter),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.md),
                  child: OperatorEventFeed(filter: _active),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  OperatorEventFilter get _active =>
      _filter ??
      (widget.simulation
          ? OperatorEventFilter.sensors
          : OperatorEventFilter.all);
}
