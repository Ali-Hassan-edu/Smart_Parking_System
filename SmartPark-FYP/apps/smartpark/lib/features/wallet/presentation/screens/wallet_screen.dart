import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';

class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(demoWalletProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const DriverMenuButton(), title: const Text('Wallet')),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (item) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'DEMO PRE-PAID BALANCE',
                    style: TextStyle(
                      color: AppColors.secondaryContainer,
                      fontSize: 12,
                      letterSpacing: 1.1,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    item.label,
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(
                      color: AppColors.onPrimary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  const Text(
                    'Used for exit payment inside SmartPark. No bank transfer.',
                    style: TextStyle(color: Color(0xFFD0E5F9)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Row(
              children: [
                const Expanded(
                  child: Text('Quick top-up', style: TextStyle(fontWeight: FontWeight.w700)),
                ),
                Text(
                  'Demo funds',
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(color: AppColors.secondaryText),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              mainAxisSpacing: AppSpacing.sm,
              crossAxisSpacing: AppSpacing.sm,
              childAspectRatio: 2.6,
              children: [
                for (final amount in [50000, 100000, 250000, 500000])
                  OutlinedButton(
                    onPressed: () => _topUp(context, ref, amount),
                    child: Text('+ ${item.currency} ${(amount / 100).toStringAsFixed(0)}'),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.lg),
            const Text('Recent activity', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            ref.watch(walletTransactionsProvider).when(
              loading: () => const LinearProgressIndicator(),
              error: (error, _) => Text(error.toString()),
              data: (rows) {
                if (rows.isEmpty) {
                  return const _ActivityCard(
                    title: 'No activity yet',
                    subtitle: 'Top-ups and parking payments appear here.',
                    amount: '',
                  );
                }
                return Column(
                  children: [
                    for (final row in rows)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: _ActivityCard(
                          title: '${row['kind']}'.replaceAll('_', ' '),
                          subtitle: '${row['created_at']}',
                          amount:
                              '${row['direction'] == 'debit' ? '-' : '+'}${item.currency} ${(((row['amount_minor'] as num?) ?? 0) / 100).toStringAsFixed(2)}',
                          credit: row['direction'] != 'debit',
                        ),
                      ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _topUp(BuildContext context, WidgetRef ref, int amount) async {
    try {
      await ref.read(addDemoFundsProvider)(amount);
    } on ApiException catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.message)),
        );
      }
    }
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({
    required this.title,
    required this.subtitle,
    required this.amount,
    this.credit = true,
  });

  final String title;
  final String subtitle;
  final String amount;
  final bool credit;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: AppColors.surfaceLow,
            child: Icon(
              credit ? Icons.south_west : Icons.north_east,
              color: credit ? AppColors.available : AppColors.occupied,
            ),
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700)),
                Text(
                  subtitle,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: AppColors.secondaryText, fontSize: 12),
                ),
              ],
            ),
          ),
          if (amount.isNotEmpty)
            Flexible(
              child: Text(
                amount,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.end,
                style: TextStyle(
                  fontWeight: FontWeight.w800,
                  color: credit ? AppColors.available : AppColors.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
