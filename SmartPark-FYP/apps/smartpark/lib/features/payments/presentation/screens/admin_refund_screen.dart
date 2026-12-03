import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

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
      staffRows('payments', columns: 'id, amount_minor, status, session_id, created_at', orderBy: 'created_at', limit: 100),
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
      setState(() => _message = 'Choose a paid completed session and enter a reason.');
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Issue simulated refund?'),
        content: const Text('This credits the full paid amount once. It does not reopen the session or change the receipt.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Back')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Refund')),
        ],
      ),
    );
    if (confirmed != true) {
      return;
    }
    setState(() => _saving = true);
    try {
      final result = await const StaffOperations().issueRefund(paymentId: _paymentId!, reason: reason);
      setState(() {
        _message = 'Refund ${result['status']} for PKR ${((result['amountMinor'] as num?) ?? 0) / 100}.';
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
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Simulated refunds')),
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return snapshot.hasError ? Center(child: Text('${snapshot.error}')) : const Center(child: CircularProgressIndicator());
          }
          final phases = {for (final row in snapshot.data![1]) '${row['id']}': '${row['phase']}'};
          final payments = snapshot.data![0].where((row) {
            return row['status'] == 'paid' && phases['${row['session_id']}'] == 'completed';
          }).toList();
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              const Text('A refund is the full paid amount, and only after the parking session is completed. Partial refunds are not supported. Demo top-ups are not parking revenue and are not listed here.'),
              const SizedBox(height: AppSpacing.md),
              if (payments.isEmpty) const Text('No completed paid sessions are eligible.'),
              for (final payment in payments)
                ListTile(
                  selected: _paymentId == payment['id'],
                  title: Text('PKR ${((payment['amount_minor'] as num?) ?? 0) / 100}'),
                  subtitle: Text('${payment['created_at']}'),
                  onTap: () => setState(() => _paymentId = '${payment['id']}'),
                ),
              TextField(controller: _reason, decoration: const InputDecoration(labelText: 'Reason')),
              if (_message != null) Padding(padding: const EdgeInsets.only(top: 8), child: Text(_message!)),
              const SizedBox(height: AppSpacing.md),
              PrimaryButton(label: _saving ? 'Processing' : 'Issue refund', onPressed: _saving ? null : _refund),
            ],
          );
        },
      ),
    );
  }
}
