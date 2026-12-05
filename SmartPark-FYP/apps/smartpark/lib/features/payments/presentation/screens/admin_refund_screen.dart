import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class AdminRefundScreen extends StatefulWidget {
  const AdminRefundScreen({super.key});

  @override
  State<AdminRefundScreen> createState() => _AdminRefundScreenState();
}

class _AdminRefundScreenState extends State<AdminRefundScreen> {
  late Future<List<List<Map<String, dynamic>>>> _future = _load();
  final _reason = TextEditingController();
  String? _paymentId;
  var _saving = false;
  String? _message;

  Future<List<List<Map<String, dynamic>>>> _load() {
    return Future.wait([
      staffRows(
        'payments',
        columns: 'id, amount_minor, status, session_id, created_at',
        orderBy: 'created_at',
        limit: 100,
      ),
      staffRows('parking_sessions', columns: 'id, phase', limit: 200),
    ]);
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<void> _refund() async {
    final reason = _reason.text.trim();
    if (_paymentId == null || reason.length < 4) {
      setState(
        () => _message = 'Choose a paid completed session and enter a reason.',
      );
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Issue simulated refund?'),
        content: const Text(
          'This credits the full paid amount once. It does not reopen the session or change the receipt.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Back'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Refund'),
          ),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _saving = true);
    try {
      final result = await const StaffOperations().issueRefund(
        paymentId: _paymentId!,
        reason: reason,
      );
      setState(() {
        _message =
            'Refund: ${adminRecordLabel(result['status'])} · ${adminRecordAmount(result['amountMinor'])}.';
        _future = _load();
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AdminRecordsWorkspace(
      section: 'Billing',
      title: 'Simulated refunds',
      icon: Icons.currency_exchange_outlined,
      description:
          'Issue a full simulated refund for a paid, completed parking session.',
      child: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError
                ? AdminRecordState.error(message: '${snapshot.error}')
                : const AdminRecordState.loading(
                    title: 'Loading eligible payments…',
                  );
          }
          final phases = {
            for (final row in snapshot.data![1])
              '${row['id']}': '${row['phase']}',
          };
          final payments = snapshot.data![0].where((row) {
            return row['status'] == 'paid' &&
                phases['${row['session_id']}'] == 'completed';
          }).toList();
          return AdminRecordSections(
            children: [
              AdminRecordPanel(
                title: 'Refund policy',
                child: const Text(
                  'Refunds credit the full payment once. Partial refunds and demo top-ups are not eligible.',
                ),
              ),
              if (payments.isEmpty)
                const AdminRecordState.empty(title: 'No eligible payments'),
              if (payments.isNotEmpty)
                AdminRecordPanel(
                  title: 'Select a payment',
                  child: AdminRecordSections(
                    children: [
                      for (final payment in payments)
                        AdminRecordEntry(
                          key: ValueKey(payment['id']),
                          selected: _paymentId == payment['id'],
                          title: adminRecordAmount(payment['amount_minor']),
                          description:
                              'Paid ${adminRecordDate(payment['created_at'])}',
                          onTap: () =>
                              setState(() => _paymentId = '${payment['id']}'),
                        ),
                    ],
                  ),
                ),
              AdminRecordPanel(
                title: 'Refund reason',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.md,
                  children: [
                    TextField(
                      controller: _reason,
                      decoration: const InputDecoration(labelText: 'Reason'),
                      minLines: 2,
                      maxLines: 4,
                    ),
                    if (_message != null)
                      Semantics(liveRegion: true, child: Text(_message!)),
                    FilledButton.icon(
                      onPressed: _saving ? null : _refund,
                      icon: Icon(
                        _saving
                            ? Icons.hourglass_empty
                            : Icons.currency_exchange_outlined,
                      ),
                      label: Text(_saving ? 'Processing…' : 'Issue refund'),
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
