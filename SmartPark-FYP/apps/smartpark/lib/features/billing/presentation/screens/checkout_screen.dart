import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/core/utils/uuid_utils.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/sessions/presentation/providers/driver_visit_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/features/sessions/presentation/widgets/driver_visit_progress.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

final _checkoutQuoteProvider = FutureProvider.autoDispose
    .family<Map<String, dynamic>, String>((ref, id) {
      return ref.watch(parkingLifecycleApiProvider).quoteCheckout(id);
    });

class CheckoutScreen extends ConsumerStatefulWidget {
  const CheckoutScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  ConsumerState<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends ConsumerState<CheckoutScreen> {
  ApiException? _error;
  bool _busy = false;
  String _paymentKey = UuidUtils.eventId();
  Map<String, dynamic>? _payment;

  @override
  void didUpdateWidget(covariant CheckoutScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.sessionId == oldWidget.sessionId) return;
    _paymentKey = UuidUtils.eventId();
    _payment = null;
    _error = null;
    _busy = false;
  }

  Future<void> _pay(String id) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(parkingLifecycleApiProvider).pay(id, _paymentKey);
      if (!mounted || widget.sessionId != id) return;
      if (result['status'] != 'paid') {
        throw ApiException(message: 'The demo wallet payment was not confirmed.');
      }
      setState(() => _payment = result);
      ref.invalidate(demoWalletProvider);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(driverVisitProvider(id));
    } catch (error) {
      if (!mounted || widget.sessionId != id) return;
      setState(() => _error = error is ApiException
          ? error
          : ApiException(message: 'Could not verify the payment. Check the visit or retry.'));
      ref.invalidate(driverVisitProvider(id));
    } finally {
      if (mounted && widget.sessionId == id) setState(() => _busy = false);
    }
  }

  Future<void> _leave(String id) async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(requestDriverExitProvider)(id);
      if (mounted && widget.sessionId == id) _openVisit(id);
    } catch (error) {
      if (!mounted || widget.sessionId != id) return;
      setState(() => _error = error is ApiException
          ? error
          : ApiException(message: 'Could not verify the exit request.'));
      ref.invalidate(driverVisitProvider(id));
    } finally {
      if (mounted && widget.sessionId == id) setState(() => _busy = false);
    }
  }

  void _openVisit(String id) =>
      context.go(RoutePaths.activeSession.replaceFirst(':sessionId', id));

  void _refreshQuote(String id) {
    setState(() => _error = null);
    ref.invalidate(_checkoutQuoteProvider(id));
  }

  Future<void> _topUp(String id) async {
    await context.push(RoutePaths.addDemoFunds);
    if (mounted && widget.sessionId == id) _refreshQuote(id);
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.sessionId;
    final visit = id == null ? null : ref.watch(driverVisitProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Checkout')),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: id == null || visit == null
              ? const Center(child: Text('Open checkout from your parking visit.'))
              : visit.when(
                  loading: () => const Center(child: CircularProgressIndicator()),
                  error: (error, _) => _list([
                    _Notice(text: error is ApiException ? error.message : 'Could not load this visit.', color: AppColors.occupied),
                    OutlinedButton(
                      onPressed: () => ref.invalidate(driverVisitProvider(id)),
                      child: const Text('Retry'),
                    ),
                  ]),
                  data: (item) => item == null
                      ? _list([
                          const Text('This parking visit was not found.'),
                          TextButton(
                            onPressed: () => context.go(RoutePaths.parkingHistory),
                            child: const Text('Parking history'),
                          ),
                        ])
                      : _checkout(id, item, visit.isLoading),
                ),
        ),
      ),
    );
  }

  Widget _checkout(String id, DriverVisit visit, bool refreshing) {
    final stage = visit.stage;
    if (stage == DriverVisitStage.paid ||
        (stage == DriverVisitStage.parked && _payment != null)) {
      return _paid(id, visit, refreshing);
    }
    if (stage != DriverVisitStage.parked) {
      return _list([
        DriverVisitProgress(stage: stage),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: stage == DriverVisitStage.completed ? 'Open completed visit' : 'View visit status',
          onPressed: () => _openVisit(id),
        ),
      ]);
    }
    return ref.watch(_checkoutQuoteProvider(id)).when(
      skipLoadingOnRefresh: false,
      loading: () => _list([
        const LinearProgressIndicator(),
        const SizedBox(height: AppSpacing.md),
        const Text('Getting your parking fee…'),
      ]),
      error: (error, _) => error is ApiException && error.code == 'ALREADY_PAID'
          ? _paid(id, visit, refreshing)
          : _list([
              _Notice(text: error is ApiException ? error.message : 'Could not load the parking fee.', color: AppColors.occupied),
              OutlinedButton(
                onPressed: () => _refreshQuote(id),
                child: const Text('Refresh fee'),
              ),
              TextButton(onPressed: () => _openVisit(id), child: const Text('View visit status')),
            ]),
      data: (quote) => _offer(id, quote, refreshing),
    );
  }

  Widget _offer(String id, Map<String, dynamic> quote, bool refreshing) {
    final currency = '${quote['currency'] ?? 'PKR'}';
    String money(Object? value) => minorLabel(value, currency: currency);
    final total = quote['totalMinor'];
    final balance = quote['walletBalanceMinor'];
    final expires = DateTime.tryParse('${quote['expiresAt']}')?.toLocal();
    final insufficient = _error?.code == 'INSUFFICIENT_FUNDS' ||
        (total is num && balance is num && balance < total);
    final expired = _error?.code == 'CHECKOUT_EXPIRED' ||
        (expires != null && !DateTime.now().isBefore(expires));
    final disabled = _busy || refreshing;
    return _list([
      if (_error case final error?) _Notice(text: error.message, color: AppColors.occupied),
      _FeeCard(
        title: 'Parking fee',
        amount: money(total),
        lines: [
          '${quote['facilityName']} · Bay ${quote['slotCode']}',
          '${quote['plate']} · ${quote['referenceCode']}',
          'Base fee ${money(quote['baseMinor'])}',
          'Surcharge ${money(quote['surchargeMinor'])}',
          'Demo wallet balance ${money(balance)}',
        ],
      ),
      const SizedBox(height: AppSpacing.sm),
      if (expired)
        const Text('This quote has expired. Refresh the fee before paying.')
      else if (expires != null)
        Text('Fee held until ${DateTimeUtils.formatTime(expires)}.'),
      const Text('This payment uses simulated funds. No bank or card is charged.'),
      const SizedBox(height: AppSpacing.lg),
      if (expired)
        PrimaryButton(
          label: 'Refresh fee',
          icon: Icons.refresh,
          onPressed: disabled ? null : () => _refreshQuote(id),
        )
      else if (insufficient)
        PrimaryButton(
          label: 'Add demo funds',
          icon: Icons.account_balance_wallet_outlined,
          onPressed: disabled ? null : () => _topUp(id),
        )
      else
        PrimaryButton(
          label: _busy ? 'Paying from demo wallet…' : 'Pay ${money(total)} from demo wallet',
          icon: Icons.payments_outlined,
          isLoading: _busy,
          onPressed: disabled || total is! num ? null : () => _pay(id),
        ),
      if (!expired)
        TextButton(
          onPressed: disabled ? null : () => _refreshQuote(id),
          child: const Text('Refresh fee'),
        ),
    ]);
  }

  Widget _paid(String id, DriverVisit visit, bool refreshing) {
    final amount = _payment?['amountMinor'] ?? visit.feeMinor;
    final balance = _payment?['balanceMinor'];
    return _list([
      if (_error case final error?) _Notice(text: error.message, color: AppColors.occupied),
      DriverVisitProgress(stage: DriverVisitStage.paid),
      const SizedBox(height: AppSpacing.md),
      if (amount != null) Text('Paid ${minorLabel(amount)} from the demo wallet.'),
      if (balance != null) Text('Remaining demo wallet balance ${minorLabel(balance)}.'),
      const SizedBox(height: AppSpacing.md),
      PrimaryButton(
        label: _busy ? 'Requesting exit…' : 'Leave parking',
        icon: Icons.logout,
        isLoading: _busy,
        onPressed: _busy || refreshing ? null : () => _leave(id),
      ),
      TextButton(
        onPressed: _busy ? null : () => _openVisit(id),
        child: const Text('View visit status'),
      ),
    ]);
  }

  Widget _list(List<Widget> children) {
    return ListView(padding: const EdgeInsets.all(AppSpacing.md), children: children);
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
