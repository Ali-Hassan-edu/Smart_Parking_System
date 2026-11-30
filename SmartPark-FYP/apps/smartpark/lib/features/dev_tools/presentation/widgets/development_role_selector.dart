import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

enum PreviewRole { guest, driver, operator, administrator }

extension PreviewRoleLabel on PreviewRole {
  String get label => switch (this) {
    PreviewRole.guest => 'Guest',
    PreviewRole.driver => 'Driver',
    PreviewRole.operator => 'Operator',
    PreviewRole.administrator => 'Administrator',
  };
}

class PreviewRoleController extends Notifier<PreviewRole> {
  @override
  PreviewRole build() => PreviewRole.driver;

  void select(PreviewRole role) => state = role;
}

final previewRoleProvider =
    NotifierProvider<PreviewRoleController, PreviewRole>(
      PreviewRoleController.new,
    );

class DevelopmentRoleSelector extends ConsumerWidget {
  const DevelopmentRoleSelector({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = ref.watch(previewRoleProvider);
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Preview role: ${role.label}'),
          const SizedBox(height: AppSpacing.xs),
          const Text(
            'This switch only labels the local preview. It does not sign you in or grant administrator access.',
          ),
          const SizedBox(height: AppSpacing.sm),
          Wrap(
            spacing: AppSpacing.xs,
            children: [
              for (final item in PreviewRole.values)
                ChoiceChip(
                  label: Text(item.label),
                  selected: item == role,
                  onSelected: (_) =>
                      ref.read(previewRoleProvider.notifier).select(item),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
