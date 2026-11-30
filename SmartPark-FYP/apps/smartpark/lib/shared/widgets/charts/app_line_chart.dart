import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';

class AppLineChart extends StatelessWidget {
  const AppLineChart({this.values = const <double>[], super.key});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A line chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var index = 0; index < values.length; index++)
                  FlSpot(index.toDouble(), values[index]),
              ],
              color: AppColors.accent,
              barWidth: 2,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}
