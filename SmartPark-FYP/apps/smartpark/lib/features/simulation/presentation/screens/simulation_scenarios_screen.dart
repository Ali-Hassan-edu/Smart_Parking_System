import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class SimulationScenario {
  const SimulationScenario({
    required this.name,
    required this.category,
    required this.description,
    required this.prerequisite,
    required this.action,
  });

  final String name;
  final String category;
  final String description;
  final String prerequisite;
  final String action;
}

const simulationScenarios = <SimulationScenario>[
  SimulationScenario(
    name: 'Three occupied readings',
    category: 'Sensors',
    description: 'Posts three matching occupied readings to the selected bay sensor.',
    prerequisite: 'Signed-in operator or administrator for the facility.',
    action: 'occupied',
  ),
  SimulationScenario(
    name: 'Three empty readings',
    category: 'Sensors',
    description: 'Posts three matching empty readings. An empty reading alone does not finish a session.',
    prerequisite: 'The bay sensor exists and the caller can operate the facility.',
    action: 'empty',
  ),
  SimulationScenario(
    name: 'Contradictory reading',
    category: 'Sensors',
    description: 'Posts occupied, then empty. The second reading resets the candidate streak.',
    prerequisite: 'The bay is not already confirmed in a way that ignores the first reading.',
    action: 'contradict',
  ),
  SimulationScenario(
    name: 'Duplicate event',
    category: 'Sensors',
    description: 'Posts the same event identifier twice. The second call must be rejected.',
    prerequisite: 'Connected operator or administrator.',
    action: 'duplicate',
  ),
];

class SimulationScenariosScreen extends StatefulWidget {
  const SimulationScenariosScreen({super.key});

  @override
  State<SimulationScenariosScreen> createState() => _SimulationScenariosScreenState();
}

class _SimulationScenariosScreenState extends State<SimulationScenariosScreen> {
  final Future<List<Map<String, dynamic>>> _slots = staffRows(
    'parking_slots',
    columns: 'id, facility_id, code',
    orderBy: 'code',
    limit: 20,
  );
  String? _slotId;
  String? _result;
  var _running = false;

  Future<Map<String, dynamic>> _post({
    required Map<String, dynamic> slot,
    required String occupancy,
    String? eventId,
  }) {
    return SupabaseGateway.guard(() async {
      final data = await SupabaseGateway.requireClient().rpc('process_sensor_event', params: {
        'p_event_id': eventId ?? UuidUtils.eventId(),
        'p_event_type': 'occupancy',
        'p_source': 'scenario-library',
        'p_facility_id': slot['facility_id'],
        'p_device_id': 'sensor-${'${slot['code']}'.toLowerCase()}',
        'p_timestamp': DateTime.now().toUtc().toIso8601String(),
        'p_sequence': DateTime.now().microsecondsSinceEpoch,
        'p_schema_version': 1,
        'p_payload': {'occupancy': occupancy},
      });
      return Map<String, dynamic>.from(data as Map);
    });
  }

  Future<void> _run(SimulationScenario scenario, Map<String, dynamic> slot) async {
    setState(() {
      _running = true;
      _result = null;
    });
    try {
      final lines = <String>[];
      if (scenario.action == 'duplicate') {
        final id = UuidUtils.eventId();
        final first = await _post(slot: slot, occupancy: 'occupied', eventId: id);
        lines.add('First accepted. Pending ${first['pendingCount']}.');
        try {
          await _post(slot: slot, occupancy: 'occupied', eventId: id);
          lines.add('Second call was accepted. That is not the expected duplicate rejection.');
        } on ApiException catch (error) {
          lines.add('Second call rejected: ${error.message}');
        }
      } else if (scenario.action == 'contradict') {
        final first = await _post(slot: slot, occupancy: 'occupied');
        final second = await _post(slot: slot, occupancy: 'empty');
        lines.add('Occupied pending ${first['pendingCount']}. Empty pending ${second['pendingCount']}, confirmed ${second['confirmedOccupancy']}.');
      } else {
        for (var index = 1; index <= 3; index++) {
          final body = await _post(slot: slot, occupancy: scenario.action);
          lines.add('Reading $index of 3: pending ${body['pendingCount']}, confirmed ${body['confirmedOccupancy']}, changed ${body['changed']}.');
        }
      }
      setState(() => _result = lines.join('\n'));
    } on ApiException catch (error) {
      setState(() => _result = error.message);
    } finally {
      if (mounted) {
        setState(() => _running = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Simulation scenarios')),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _slots,
        builder: (context, snapshot) {
          final slots = snapshot.data ?? const <Map<String, dynamic>>[];
          final selected = slots.cast<Map<String, dynamic>?>().firstWhere(
            (slot) => slot?['id'] == _slotId,
            orElse: () => slots.isEmpty ? null : slots.first,
          );
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('Sensor scenarios call process_sensor_event. Reservation, payment, and exit scenarios stay on the digital twin so they use the same ticket and session that the driver created. This page does not mark those scenarios successful by itself.'),
              const SizedBox(height: AppSpacing.md),
              if (slots.isEmpty) const Text('No bays were returned for this account.'),
              if (slots.isNotEmpty)
                DropdownButtonFormField<String>(
                  initialValue: selected?['id'] as String?,
                  decoration: const InputDecoration(labelText: 'Bay'),
                  items: [for (final slot in slots) DropdownMenuItem(value: '${slot['id']}', child: Text('${slot['code']}'))],
                  onChanged: (value) => setState(() => _slotId = value),
                ),
              const SizedBox(height: AppSpacing.md),
              for (final scenario in simulationScenarios) ...[
                Text(scenario.category, style: const TextStyle(color: AppColors.secondaryText, fontSize: 12)),
                Text(scenario.name, style: Theme.of(context).textTheme.titleMedium),
                Text(scenario.description),
                Text(scenario.prerequisite, style: const TextStyle(color: AppColors.secondaryText)),
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: _running || selected == null ? null : () => _run(scenario, selected),
                    child: Text(_running ? 'Running' : 'Run against this bay'),
                  ),
                ),
                const Divider(),
              ],
              if (_result != null) Text(_result!),
            ],
          );
        },
      ),
    );
  }
}
