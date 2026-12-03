import 'package:flutter/material.dart';
import 'package:smartpark/core/constants/app_constants.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    required this.feature,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String feature;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(leading: const AppBackButton(), title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(AppConstants.appName, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(feature, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(title, style: theme.textTheme.headlineMedium),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(subtitle!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.lg),
            const AppCard(
              child: Text(
                'Phase 1 placeholder. The final layout will follow the Google Stitch design for this screen.',
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              ...actions,
            ],
          ],
        ),
      ),
    );
  }
}
