import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';

class ParkingSearchFilters {
  const ParkingSearchFilters({this.type = 'all', this.onlyAvailable = false});

  final String type;
  final bool onlyAvailable;
}

class ParkingFilterSheet extends StatefulWidget {
  const ParkingFilterSheet({
    this.initial = const ParkingSearchFilters(),
    super.key,
  });

  final ParkingSearchFilters initial;

  @override
  State<ParkingFilterSheet> createState() => _ParkingFilterSheetState();
}

class _ParkingFilterSheetState extends State<ParkingFilterSheet> {
  late String _type = widget.initial.type;
  late bool _onlyAvailable = widget.initial.onlyAvailable;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.background,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            Text('Search filters', style: Theme.of(context).textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.sm),
            const Text(
              'Vehicle type and current availability change the facility list. Arrival time, duration, and the exact fee are chosen when you reserve a bay, because the server quote is the price that is charged.',
              style: TextStyle(color: AppColors.secondaryText),
            ),
            const SizedBox(height: AppSpacing.md),
            const Text('Vehicle type', style: TextStyle(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(label: const Text('All'), selected: _type == 'all', onSelected: (_) => setState(() => _type = 'all')),
                ChoiceChip(label: const Text('Car'), selected: _type == 'car', onSelected: (_) => setState(() => _type = 'car')),
                ChoiceChip(label: const Text('Motorcycle'), selected: _type == 'motorcycle', onSelected: (_) => setState(() => _type = 'motorcycle')),
              ],
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text('Only facilities with a free matching bay'),
              value: _onlyAvailable,
              onChanged: (value) => setState(() => _onlyAvailable = value),
            ),
            const SizedBox(height: AppSpacing.md),
            Row(
              children: [
                TextButton(
                  onPressed: () => setState(() {
                    _type = 'all';
                    _onlyAvailable = false;
                  }),
                  child: const Text('Reset'),
                ),
                const Spacer(),
                SizedBox(
                  width: 140,
                  child: PrimaryButton(
                    label: 'Apply',
                    onPressed: () => Navigator.of(context).pop(
                      ParkingSearchFilters(type: _type, onlyAvailable: _onlyAvailable),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
