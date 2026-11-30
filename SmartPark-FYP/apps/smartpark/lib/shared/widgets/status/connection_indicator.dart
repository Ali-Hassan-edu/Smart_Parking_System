import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/connection_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';

class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({required this.status, super.key});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ConnectionStatus.online => AppColors.available,
      ConnectionStatus.offline => AppColors.offline,
      ConnectionStatus.reconnecting => AppColors.reserved,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(status.name),
      ],
    );
  }
}
