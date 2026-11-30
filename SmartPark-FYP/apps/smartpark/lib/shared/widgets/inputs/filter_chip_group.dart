import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_spacing.dart';

class FilterChipGroup extends StatelessWidget {
  const FilterChipGroup({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option),
            selected: option == selected,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }
}
