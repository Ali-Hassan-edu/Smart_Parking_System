import 'package:flutter/material.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_event_feed.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class SimulationEventLogsScreen extends StatefulWidget {
  const SimulationEventLogsScreen({super.key});

  @override
  State<SimulationEventLogsScreen> createState() =>
      _SimulationEventLogsScreenState();
}

class _SimulationEventLogsScreenState extends State<SimulationEventLogsScreen> {
  OperatorEventFilter _filter = OperatorEventFilter.sensors;

  @override
  Widget build(BuildContext context) => AdminRecordsWorkspace(
    section: 'Digital twin',
    title: 'Yard event log',
    icon: Icons.receipt_long_outlined,
    description:
        'Review recent sensor readings, gate decisions, and reservation updates.',
    actions: [
      for (final (filter, label) in const [
        (OperatorEventFilter.all, 'All'),
        (OperatorEventFilter.sensors, 'Sensors'),
        (OperatorEventFilter.gates, 'Gates'),
        (OperatorEventFilter.reservations, 'Reservations'),
      ])
        ChoiceChip(
          selected: filter == _filter,
          label: Text(label),
          onSelected: (_) => setState(() => _filter = filter),
        ),
    ],
    child: AdminRecordPanel(child: OperatorEventFeed(filter: _filter)),
  );
}
