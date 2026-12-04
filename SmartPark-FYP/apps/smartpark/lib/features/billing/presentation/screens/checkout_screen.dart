import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  Map<String, dynamic>? _quote;
  String? _error;
  bool _busy = false;
  String? _paidMessage;

  @override
  void initState() {
    super.initState();
    Future<void>.microtask(_load);
  }

  Future<void> _load() async {
    final id = widget.sessionId;
    if (id == null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final quote = await ref.read(parkingLifecycleApiProvider).quoteCheckout(id);
      setState(() => _quote = quote);
    } on ApiException catch (error) {
      if (error.code == 'ALREADY_PAID') {
        setState(() => _paidMessage = 'The fee is already paid. You can leave now.');
      } else {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _pay() async {
    final id = widget.sessionId;
    if (id == null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(parkingLifecycleApiProvider).pay(
        id,
        UuidUtils.eventId(),
      );
      ref.invalidate(demoWalletProvider);
      ref.invalidate(activeParkingSessionProvider);
      final balance = await _walletBalance();
      setState(() {
        _paidMessage = 'Paid ${minorLabel(result['amountMinor'])} from the demo wallet.';
        final quote = _quote;
        if (quote != null && balance != null) {
          _quote = {...quote, 'walletBalanceMinor': balance};
        }
      });
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  /// The balance after payment, read from the wallet itself rather than the quote taken before paying.
  Future<int?> _walletBalance() async {
    try {
      final client = SupabaseGateway.requireClient();
      final userId = client.auth.currentUser?.id;
      if (userId == null) {
        return null;
      }
      final row = await client.from('wallets').select('balance_minor').eq('user_id', userId).maybeSingle();
      final value = row?['balance_minor'];
      return value is num ? value.toInt() : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _leave() async {
    final id = widget.sessionId;
    if (id == null) {
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(parkingLifecycleApiProvider).departAfterPayment(id);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      ref.invalidate(demoWalletProvider);
      final receiptId = result['receiptId'];
      if (!mounted) {
        return;
      }
      if (receiptId == null || '$receiptId'.isEmpty) {
        context.go(RoutePaths.driverHome);
        return;
      }
      context.go(RoutePaths.parkingReceipt.replaceFirst(':receiptId', '$receiptId'));
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final quote = _quote;
    final total = quote == null ? 0 : _int(quote['totalMinor']);
    final balance = quote == null ? 0 : _int(quote['walletBalanceMinor']);
    final short = quote != null && balance < total;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Checkout')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          if (_busy) const LinearProgressIndicator(),
          if (_error != null) _Notice(text: _error!, color: AppColors.occupied),
          if (_paidMessage != null)
            _Notice(text: _paidMessage!, color: AppColors.available),
          if (quote != null) ...[
            _FeeCard(
              title: 'Parking fee',
              amount: minorLabel(quote['totalMinor']),
              lines: [
                '${quote['facilityName']} · Bay ${quote['slotCode']}',
                '${quote['plate']} · ${quote['referenceCode']}',
                'Base ${minorLabel(quote['baseMinor'])}',
                'Peak ${minorLabel(quote['surchargeMinor'])}',
                'Demo wallet ${minorLabel(quote['walletBalanceMinor'])}',
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'This amount is frozen for 10 minutes. Leaving does not add a second charge.',
              style: TextStyle(color: AppColors.secondaryText, height: 1.35, fontSize: 15),
            ),
          ],
          const SizedBox(height: AppSpacing.lg),
          if (_paidMessage != null)
            PrimaryButton(
              label: _busy ? 'Leaving' : 'Leave parking',
              icon: Icons.logout,
              onPressed: _busy ? null : _leave,
            )
          else if (short)
            PrimaryButton(
              label: 'Add demo funds',
              icon: Icons.account_balance_wallet_outlined,
              onPressed: () => context.go(RoutePaths.wallet),
            )
          else
            PrimaryButton(
              label: quote == null ? 'Waiting for the fee' : 'Pay ${minorLabel(quote['totalMinor'])}',
              icon: Icons.payments_outlined,
              onPressed: quote == null || _busy ? null : _pay,
            ),
          const SizedBox(height: AppSpacing.sm),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: _busy ? null : _load,
              child: const Text('Refresh fee'),
            ),
          ),
        ],
      ),
    );
  }

  int _int(Object? value) {
    if (value is int) {
      return value;
    }
    if (value is num) {
      return value.toInt();
    }
    return int.tryParse('$value') ?? 0;
  }
}

class _FeeCard extends StatelessWidget {
  const _FeeCard({
    required this.title,
    required this.amount,
    required this.lines,
  });

  final String title;
  final String amount;
  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 1.5),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w700,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            amount,
            style: const TextStyle(
              color: AppColors.primary,
              fontWeight: FontWeight.w800,
              fontSize: 32,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          for (final line in lines)
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                line,
                style: const TextStyle(
                  color: AppColors.onSurface,
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _Notice extends StatelessWidget {
  const _Notice({required this.text, required this.color});

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color, width: 1.5),
      ),
      child: Text(
        text,
        style: TextStyle(color: color, fontWeight: FontWeight.w700, fontSize: 16, height: 1.35),
      ),
    );
  }
}
