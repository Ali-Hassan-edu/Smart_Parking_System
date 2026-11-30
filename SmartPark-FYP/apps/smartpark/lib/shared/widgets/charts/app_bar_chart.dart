import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';

class AppBarChart extends StatelessWidget {
  const AppBarChart({this.values = const <double>[], super.key});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A bar chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          barGroups: [
            for (var index = 0; index < values.length; index++)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(toY: values[index], color: AppColors.accent),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
