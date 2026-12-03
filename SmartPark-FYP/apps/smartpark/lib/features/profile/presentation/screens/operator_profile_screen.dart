import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorProfileScreen extends ConsumerWidget {
  const OperatorProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionControllerProvider).session;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Operator profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Text(session?.fullName.isNotEmpty == true ? session!.fullName : 'Operator'),
          Text(session?.email ?? ''),
          Text(session?.role.name ?? ''),
          const SizedBox(height: AppSpacing.md),
          const Text('This account can operate only the facilities assigned to it.'),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Sign out',
            onPressed: () async {
              await ref.read(authSessionControllerProvider.notifier).logout();
              if (context.mounted) {
                context.go(RoutePaths.login);
              }
            },
          ),
        ],
      ),
    );
  }
}
