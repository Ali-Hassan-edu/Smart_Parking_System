import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';

class SensorStatusIndicator extends StatelessWidget {
  const SensorStatusIndicator({required this.health, super.key});

  final SensorHealthStatus health;

  @override
  Widget build(BuildContext context) {
    final color = health == SensorHealthStatus.healthy
        ? AppColors.available
        : AppColors.reserved;
    return StatusBadge(label: health.name, color: color);
  }
}
