import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AddDemoFundsScreen extends ConsumerWidget {
  const AddDemoFundsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final wallet = ref.watch(demoWalletProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Add demo funds')),
      body: wallet.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (item) => ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Current balance ${item.label}'),
            const SizedBox(height: AppSpacing.sm),
            const Text('These funds are simulated. No bank or card is charged.'),
            const SizedBox(height: AppSpacing.lg),
            for (final amount in [50000, 100000, 200000]) ...[
              PrimaryButton(
                label: 'Add ${item.currency} ${(amount / 100).toStringAsFixed(0)}',
                onPressed: () async {
                  try {
                    await ref.read(addDemoFundsProvider)(amount);
                  } on ApiException catch (error) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error.message)),
                      );
                    }
                  }
                },
              ),
              const SizedBox(height: AppSpacing.sm),
            ],
          ],
        ),
      ),
    );
  }
}
