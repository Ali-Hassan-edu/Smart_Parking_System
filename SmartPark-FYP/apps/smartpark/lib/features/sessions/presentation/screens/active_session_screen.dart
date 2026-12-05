import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/sessions/presentation/providers/driver_visit_provider.dart';
import 'package:smartpark/features/sessions/presentation/widgets/driver_visit_progress.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  ConsumerState<ActiveSessionScreen> createState() => _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  bool _busy = false;
  String? _error;

  @override
  Widget build(BuildContext context) {
    final id = widget.sessionId;
    final session = id == null ? null : ref.watch(driverVisitProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Parking visit'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: id == null || session == null
              ? const Center(child: Text('Open this from your parking visit.'))
              : session.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => ListView(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    children: [
                      Text(
                        error is ApiException
                            ? error.message
                            : 'Could not refresh this visit.',
                      ),
                      TextButton(
                        onPressed: () => _refresh(id),
                        child: const Text('Retry'),
                      ),
                    ],
                  ),
                  data: (item) => item == null
                      ? Center(
                          child: TextButton(
                            onPressed: () => context.go(RoutePaths.parkingHistory),
                            child: const Text('Visit not found. Open parking history'),
                          ),
                        )
                      : _visit(context, id, item, session.isLoading),
                ),
        ),
      ),
    );
  }

  Widget _visit(BuildContext context, String id, DriverVisit visit, bool refreshing) {
    final stage = visit.stage;
    final theme = Theme.of(context);
    final started = visit.startedAt;
    final ended = visit.endedAt;
    final receipt = visit.receiptId;
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Text('${visit.facilityName} · Bay ${visit.slotCode}', style: theme.textTheme.headlineSmall),
        Text([visit.referenceCode, ?visit.plate].join(' · ')),
        if (started != null)
          Text('Entry ${DateTimeUtils.formatDate(started)} · ${DateTimeUtils.formatTime(started)}'),
        if (ended != null)
          Text('Exit ${DateTimeUtils.formatDate(ended)} · ${DateTimeUtils.formatTime(ended)}'),
        if (visit.feeMinor != null) Text('Fee ${minorLabel(visit.feeMinor)}'),
        const SizedBox(height: AppSpacing.md),
        DriverVisitProgress(stage: stage),
        const SizedBox(height: AppSpacing.md),
        if (_error case final message?)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.sm),
            child: Text(message, style: TextStyle(color: theme.colorScheme.error)),
          ),
        if (stage == DriverVisitStage.parked)
          PrimaryButton(
            label: 'Review fee and pay',
            icon: Icons.payments_outlined,
            onPressed: refreshing
                ? null
                : () => context.push(RoutePaths.checkout.replaceFirst(':sessionId', id)),
          ),
        if (stage == DriverVisitStage.paid)
          PrimaryButton(
            label: _busy ? 'Requesting exit…' : 'Leave parking',
            icon: Icons.logout,
            isLoading: _busy,
            onPressed: refreshing || _busy ? null : () => _leave(id),
          ),
        if (stage == DriverVisitStage.completed) ...[
          if (receipt != null)
            PrimaryButton(
              label: 'View receipt',
              icon: Icons.receipt_long_outlined,
              onPressed: () => context.push(
                RoutePaths.parkingReceipt.replaceFirst(':receiptId', receipt),
              ),
            )
          else
            const Text('No receipt is available for this visit.'),
          TextButton(
            onPressed: () => context.go(RoutePaths.parkingHistory),
            child: const Text('Parking history'),
          ),
        ] else ...[
          TextButton.icon(
            onPressed: refreshing || _busy ? null : () => _refresh(id),
            icon: const Icon(Icons.refresh),
            label: Text(refreshing ? 'Refreshing…' : 'Refresh visit status'),
          ),
          if (visit.bookingId case final bookingId?)
            TextButton(
              onPressed: () => context.push(
                RoutePaths.qrTicket.replaceFirst(':bookingId', bookingId),
              ),
              child: const Text('Open gate pass'),
            ),
        ],
      ],
    );
  }

  void _refresh(String id) {
    setState(() => _error = null);
    ref.invalidate(driverVisitProvider(id));
  }

  Future<void> _leave(String id) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(requestDriverExitProvider)(id);
      if (mounted) await ref.read(driverVisitProvider(id).future);
    } catch (error) {
      if (mounted) {
        setState(() => _error = error is ApiException
            ? error.message
            : 'Could not verify the exit request. Refresh the visit before retrying.');
        ref.invalidate(driverVisitProvider(id));
      }
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }
}
