import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';

class DonutSlice {
  const DonutSlice({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final double value;
  final Color color;
}

class AppDonutChart extends StatelessWidget {
  const AppDonutChart({this.slices = const <DonutSlice>[], super.key});

  final List<DonutSlice> slices;

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A donut chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: PieChart(
        PieChartData(
          centerSpaceRadius: 36,
          sections: [
            for (final slice in slices)
              PieChartSectionData(
                value: slice.value,
                color: slice.color,
                title: slice.label,
              ),
          ],
        ),
      ),
    );
  }
}
