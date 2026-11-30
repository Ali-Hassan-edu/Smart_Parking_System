import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';

class AppHeatmap extends StatelessWidget {
  const AppHeatmap({
    this.cells = const <double>[],
    this.columns = 6,
    super.key,
  });

  final List<double> cells;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) {
      return const EmptyState(
        title: 'No heatmap data',
        message:
            'Occupancy intensity will appear when snapshots are connected.',
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
      ),
      itemBuilder: (context, index) {
        final alpha = (cells[index].clamp(0, 1) * 0.85) + 0.1;
        return ColoredBox(color: AppColors.accent.withValues(alpha: alpha));
      },
    );
  }
}
