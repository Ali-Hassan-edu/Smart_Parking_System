import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/data/activity_entry.dart';

class OperatorGateControlScreen extends StatefulWidget {
  const OperatorGateControlScreen({this.adminView = false, super.key});

  final bool adminView;

  @override
  State<OperatorGateControlScreen> createState() =>
      _OperatorGateControlScreenState();
}

class _OperatorGateControlScreenState extends State<OperatorGateControlScreen> {
  final _token = TextEditingController();
  final _sessionId = TextEditingController();
  final _api = const ParkingLifecycleApi();
  String? _message;
  bool _pending = false;
  bool _failed = false;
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
    if (_pending) return;
    if (widget.adminView && _token.text.trim().isEmpty) {
      setState(() {
        _message = 'Enter a ticket code before authorizing entry.';
        _failed = true;
      });
      return;
    }
    if (widget.adminView) setState(() => _pending = true);
    try {
      final result = await _api.authorizeEntry(_token.text);
      if (!mounted) return;
      setState(() {
        _message = 'Entry authorized for session ${result['sessionId']}.';
        _failed = false;
        _sessionId.text = '${result['sessionId']}';
        _events = staffRows('gate_events', orderBy: 'created_at', limit: 20);
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _failed = true;
        });
      }
    } finally {
      if (mounted && widget.adminView) setState(() => _pending = false);
    }
  }

  Future<void> _exit() async {
    if (_pending) return;
    if (widget.adminView && _sessionId.text.trim().isEmpty) {
      setState(() {
        _message = 'Enter a session ID before authorizing exit.';
        _failed = true;
      });
      return;
    }
    if (widget.adminView) setState(() => _pending = true);
    try {
      await _api.authorizeExit(_sessionId.text.trim());
      if (!mounted) return;
      setState(() {
        _message = 'Exit authorized. The barrier may open in the simulator.';
        _failed = false;
        _events = staffRows('gate_events', orderBy: 'created_at', limit: 20);
      });
    } on ApiException catch (error) {
      if (mounted) {
        setState(() {
          _message = error.message;
          _failed = true;
        });
      }
    } finally {
      if (mounted && widget.adminView) setState(() => _pending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.adminView) return _adminView(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Gate control'),
      ),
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

  Widget _adminView(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Gate control'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(18),
        children: [
          Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Authorize gate access',
                    style: theme.textTheme.headlineMedium,
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'A barrier opens only after the server authorizes the request.',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 20),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final width = constraints.maxWidth >= 630
                          ? (constraints.maxWidth - 12) / 2
                          : constraints.maxWidth;
                      return Wrap(
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          SizedBox(
                            width: width,
                            child: _accessCard(
                              title: 'Entry lane',
                              field: 'Ticket code',
                              action: 'Authorize entry',
                              icon: Icons.login,
                              controller: _token,
                              submit: _entry,
                            ),
                          ),
                          SizedBox(
                            width: width,
                            child: _accessCard(
                              title: 'Exit lane',
                              field: 'Session ID',
                              action: 'Authorize exit',
                              icon: Icons.logout,
                              controller: _sessionId,
                              submit: _exit,
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                  if (_pending) ...[
                    const SizedBox(height: 12),
                    const LinearProgressIndicator(
                      semanticsLabel: 'Authorizing request',
                    ),
                  ],
                  AnimatedSwitcher(
                    duration: AdminConsoleTheme.motionOf(context),
                    child: _message == null
                        ? const SizedBox.shrink()
                        : Padding(
                            key: ValueKey((_message, _failed)),
                            padding: const EdgeInsets.only(top: 12),
                            child: Semantics(
                              liveRegion: true,
                              child: DecoratedBox(
                                decoration: BoxDecoration(
                                  color: _failed
                                      ? scheme.errorContainer
                                      : scheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(9),
                                ),
                                child: Padding(
                                  padding: const EdgeInsets.all(12),
                                  child: Text(
                                    _message!,
                                    style: TextStyle(
                                      color: _failed
                                          ? scheme.onErrorContainer
                                          : scheme.onPrimaryContainer,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                  ),
                  const SizedBox(height: 22),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Wrap(
                            alignment: WrapAlignment.spaceBetween,
                            crossAxisAlignment: WrapCrossAlignment.center,
                            children: [
                              Text(
                                'Recent gate events',
                                style: theme.textTheme.titleLarge,
                              ),
                              TextButton(
                                onPressed: () =>
                                    context.go(RoutePaths.adminGateLogs),
                                child: const Text('Open gate log'),
                              ),
                            ],
                          ),
                          const Divider(),
                          FutureBuilder<List<Map<String, dynamic>>>(
                            future: _events,
                            builder: (context, snapshot) {
                              if (snapshot.connectionState !=
                                      ConnectionState.done &&
                                  !snapshot.hasData) {
                                return const LinearProgressIndicator(
                                  semanticsLabel: 'Loading gate events',
                                );
                              }
                              if (snapshot.hasError) {
                                return Wrap(
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    const Text(
                                      'Gate events could not be loaded.',
                                    ),
                                    TextButton(
                                      onPressed: () {
                                        final events = staffRows(
                                          'gate_events',
                                          orderBy: 'created_at',
                                          limit: 20,
                                        );
                                        setState(() {
                                          _events = events;
                                        });
                                      },
                                      child: const Text('Try again'),
                                    ),
                                  ],
                                );
                              }
                              final rows =
                                  snapshot.data ??
                                  const <Map<String, dynamic>>[];
                              if (rows.isEmpty) {
                                return const Padding(
                                  padding: EdgeInsets.only(top: 12),
                                  child: Text('No gate events recorded.'),
                                );
                              }
                              return Column(
                                children: [
                                  for (final (index, row) in rows.indexed) ...[
                                    if (index > 0) const Divider(),
                                    ActivityEntry(
                                      key: ValueKey(row['id']),
                                      title: switch (row['direction']) {
                                        'entry' => 'Entry gate',
                                        'exit' => 'Exit gate',
                                        _ => 'Gate event',
                                      },
                                      detail: 'Authorization request',
                                      time: _eventTime(
                                        context,
                                        row['created_at'],
                                      ),
                                      icon: Icons.sensor_door_outlined,
                                      status:
                                          row['outcome']?.toString().replaceAll(
                                            '_',
                                            ' ',
                                          ) ??
                                          'Unknown',
                                      color: switch (row['outcome']) {
                                        'authorized' ||
                                        'allowed' => scheme.primary,
                                        'denied' || 'rejected' => scheme.error,
                                        _ => scheme.onSurfaceVariant,
                                      },
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _accessCard({
    required String title,
    required String field,
    required String action,
    required IconData icon,
    required TextEditingController controller,
    required VoidCallback submit,
  }) => Card(
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          TextField(
            controller: controller,
            enabled: !_pending,
            decoration: InputDecoration(labelText: field),
            onSubmitted: (_) => submit(),
          ),
          const SizedBox(height: 12),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: FilledButton.icon(
              onPressed: _pending ? null : submit,
              icon: Icon(icon),
              label: Text(action),
            ),
          ),
        ],
      ),
    ),
  );
}

String _eventTime(BuildContext context, Object? raw) {
  final time = DateTime.tryParse(raw?.toString() ?? '')?.toLocal();
  if (time == null) return '';
  final format = MaterialLocalizations.of(context);
  return '${format.formatShortDate(time)} · ${format.formatTimeOfDay(TimeOfDay.fromDateTime(time))}';
}
