import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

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
    description:
        'Posts three matching occupied readings to the selected bay sensor.',
    prerequisite: 'Signed-in operator or administrator for the facility.',
    action: 'occupied',
  ),
  SimulationScenario(
    name: 'Three empty readings',
    category: 'Sensors',
    description:
        'Posts three matching empty readings. An empty reading alone does not finish a session.',
    prerequisite:
        'The bay sensor exists and the caller can operate the facility.',
    action: 'empty',
  ),
  SimulationScenario(
    name: 'Contradictory reading',
    category: 'Sensors',
    description:
        'Posts occupied, then empty. The second reading resets the candidate streak.',
    prerequisite:
        'The bay is not already confirmed in a way that ignores the first reading.',
    action: 'contradict',
  ),
  SimulationScenario(
    name: 'Duplicate event',
    category: 'Sensors',
    description:
        'Posts the same event identifier twice. The second call must be rejected.',
    prerequisite: 'Connected operator or administrator.',
    action: 'duplicate',
  ),
];

class SimulationScenariosScreen extends StatefulWidget {
  const SimulationScenariosScreen({super.key});

  @override
  State<SimulationScenariosScreen> createState() =>
      _SimulationScenariosScreenState();
}

class _SimulationScenariosScreenState extends State<SimulationScenariosScreen> {
  late Future<List<Map<String, dynamic>>> _slots = _load();
  Future<List<Map<String, dynamic>>> _load() => staffRows(
    'virtual_sensors',
    columns:
        'id, facility_id, device_id, last_sequence, parking_slots(code), facilities(name)',
    orderBy: 'device_id',
    limit: 100,
  );
  String? _slotId;
  final _results = <({String message, bool error, DateTime time})>[];
  var _running = false;

  Future<Map<String, dynamic>> _post({
    required Map<String, dynamic> slot,
    required String occupancy,
    required int sequence,
    String? eventId,
  }) {
    return SupabaseGateway.guard(() async {
      final data = await SupabaseGateway.requireClient().rpc(
        'process_sensor_event',
        params: {
          'p_event_id': eventId ?? UuidUtils.eventId(),
          'p_event_type': 'occupancy',
          'p_source': 'scenario-library',
          'p_facility_id': slot['facility_id'],
          'p_device_id': slot['device_id'],
          'p_timestamp': DateTime.now().toUtc().toIso8601String(),
          'p_sequence': sequence,
          'p_schema_version': 1,
          'p_payload': {'occupancy': occupancy},
        },
      );
      return Map<String, dynamic>.from(data as Map);
    });
  }

  Future<void> _run(
    SimulationScenario scenario,
    Map<String, dynamic> slot,
  ) async {
    setState(() {
      _running = true;
      _results.clear();
    });
    final oldSequence = (slot['last_sequence'] as num?)?.toInt() ?? 0;
    var sequence = DateTime.now().microsecondsSinceEpoch;
    if (sequence <= oldSequence) sequence = oldSequence + 1;
    Future<Map<String, dynamic>> reading(String occupancy, {String? eventId}) =>
        _post(
          slot: slot,
          occupancy: occupancy,
          sequence: sequence++,
          eventId: eventId,
        );
    void log(String message, {bool error = false}) {
      if (mounted) {
        setState(
          () => _results.add((
            message: message,
            error: error,
            time: DateTime.now(),
          )),
        );
      }
    }

    try {
      if (scenario.action == 'duplicate') {
        final id = UuidUtils.eventId();
        final first = await reading('occupied', eventId: id);
        log('First accepted. Pending ${first['pendingCount']}.');
        if (!mounted) return;
        try {
          await reading('occupied', eventId: id);
          log(
            'Second call was accepted. Expected duplicate rejection.',
            error: true,
          );
        } on ApiException catch (error) {
          log(
            'Second call rejected: ${error.message}',
            error: error.code != 'DUPLICATE_EVENT',
          );
        }
      } else if (scenario.action == 'contradict') {
        final first = await reading('occupied');
        if (!mounted) return;
        final second = await reading('empty');
        log(
          'Occupied pending ${first['pendingCount']}. Empty pending ${second['pendingCount']}; confirmed ${second['confirmedOccupancy']}.',
        );
      } else {
        for (var index = 1; index <= 3; index++) {
          if (!mounted) return;
          final body = await reading(scenario.action);
          log(
            'Reading $index of 3: pending ${body['pendingCount']}, confirmed ${body['confirmedOccupancy']}, changed ${body['changed']}.',
          );
        }
      }
    } catch (error) {
      log(
        error is ApiException
            ? error.message
            : 'The scenario could not be completed. Check your connection.',
        error: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _running = false;
          _slots = _load();
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Digital twin',
      title: 'Sensor scenarios',
      icon: Icons.route_outlined,
      description:
          'Send a sensor reading to a selected bay and inspect the server response. Reservation, payment, and exit scenarios stay in the digital twin.',
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _slots,
        builder: (context, snapshot) {
          final slots = snapshot.data ?? const <Map<String, dynamic>>[];
          final selected = slots.cast<Map<String, dynamic>?>().firstWhere(
            (slot) => slot?['id'] == _slotId,
            orElse: () => slots.isEmpty ? null : slots.first,
          );
          return AdminRecordSections(
            children: [
              if (snapshot.connectionState == ConnectionState.waiting &&
                  slots.isEmpty)
                const AdminRecordState.loading(title: 'Loading bay sensors…'),
              if (snapshot.hasError)
                AdminRecordState.error(
                  message: 'Could not load bay sensors.',
                  action: TextButton(
                    onPressed: () {
                      final slots = _load();
                      setState(() {
                        _slots = slots;
                      });
                    },
                    child: const Text('Try again'),
                  ),
                )
              else if (snapshot.connectionState == ConnectionState.done &&
                  slots.isEmpty)
                const AdminRecordState.empty(
                  title: 'No sensors available',
                  message:
                      'Assign a sensor to a bay before running a scenario.',
                ),
              if (slots.isNotEmpty)
                AdminRecordPanel(
                  title: 'Target bay',
                  child: DropdownButtonFormField<String>(
                    key: ValueKey(selected?['id']),
                    initialValue: selected?['id'] as String?,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Bay sensor'),
                    items: [
                      for (final slot in slots)
                        DropdownMenuItem(
                          value: '${slot['id']}',
                          child: Text(
                            '${(slot['parking_slots'] as Map?)?['code'] ?? slot['device_id']} · ${(slot['facilities'] as Map?)?['name'] ?? 'Yard'}',
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                    ],
                    onChanged: _running
                        ? null
                        : (value) => setState(() => _slotId = value),
                  ),
                ),
              AdminRecordFields(
                children: [
                  for (final scenario in simulationScenarios)
                    AdminRecordPanel(
                      title: scenario.name,
                      description: scenario.description,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: AppSpacing.sm,
                        children: [
                          Text(
                            scenario.category,
                            style: Theme.of(context).textTheme.labelLarge,
                          ),
                          Text(scenario.prerequisite),
                          OutlinedButton.icon(
                            onPressed: _running || selected == null
                                ? null
                                : () => _run(scenario, selected),
                            icon: const Icon(Icons.play_arrow),
                            label: const Text('Run against this bay'),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
              if (_running)
                const LinearProgressIndicator(
                  semanticsLabel: 'Running scenario',
                ),
              if (_results.isNotEmpty)
                AdminRecordPanel(
                  title: 'Scenario results',
                  child: Column(
                    children: [
                      for (final (index, entry) in _results.indexed)
                        ActivityEntry(
                          key: ValueKey(entry.time),
                          title: 'Result ${index + 1}',
                          detail: entry.message,
                          time: TimeOfDay.fromDateTime(
                            entry.time,
                          ).format(context),
                          icon: entry.error
                              ? Icons.warning_amber
                              : Icons.sensors,
                          status: entry.error ? 'Needs attention' : 'Recorded',
                          color: entry.error
                              ? AppColors.occupied
                              : AppColors.accent,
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
