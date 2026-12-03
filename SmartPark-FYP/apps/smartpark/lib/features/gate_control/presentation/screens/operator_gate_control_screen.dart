import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorGateControlScreen extends StatefulWidget {
  const OperatorGateControlScreen({super.key});

  @override
  State<OperatorGateControlScreen> createState() =>
      _OperatorGateControlScreenState();
}

class _OperatorGateControlScreenState extends State<OperatorGateControlScreen> {
  final _token = TextEditingController();
  final _sessionId = TextEditingController();
  final _api = const ParkingLifecycleApi();
  String? _message;
  late Future<List<Map<String, dynamic>>> _events;

  @override
  void initState() {
    super.initState();
    _events = staffRows('gate_events', orderBy: 'created_at', limit: 20);
  }

  @override
  void dispose() {
    _token.dispose();
    _sessionId.dispose();
    super.dispose();
  }

  Future<void> _entry() async {
    try {
      final result = await _api.authorizeEntry(_token.text);
      setState(() {
        _message = 'Entry authorized for session ${result['sessionId']}.';
        _sessionId.text = '${result['sessionId']}';
        _events = staffRows('gate_events', orderBy: 'created_at', limit: 20);
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _exit() async {
    try {
      await _api.authorizeExit(_sessionId.text.trim());
      setState(() {
        _message = 'Exit authorized. The barrier may open in the simulator.';
        _events = staffRows('gate_events', orderBy: 'created_at', limit: 20);
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Gate control')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('A gate opens only after the server accepts the request.'),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _token,
            decoration: const InputDecoration(labelText: 'Ticket code'),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(label: 'Authorize entry', onPressed: _entry),
          const SizedBox(height: AppSpacing.md),
          TextField(
            controller: _sessionId,
            decoration: const InputDecoration(labelText: 'Session id'),
          ),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(label: 'Authorize exit', onPressed: _exit),
          if (_message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_message!),
          ],
          const SizedBox(height: AppSpacing.lg),
          const Text('Recent gate events'),
          FutureBuilder<List<Map<String, dynamic>>>(
            future: _events,
            builder: (context, snapshot) {
              final rows = snapshot.data ?? [];
              return Column(
                children: [
                  for (final row in rows)
                    ListTile(
                      title: Text('${row['direction']} · ${row['outcome']}'),
                      subtitle: Text('${row['created_at']}'),
                    ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}
