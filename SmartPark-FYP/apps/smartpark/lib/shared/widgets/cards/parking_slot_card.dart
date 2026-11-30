import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class ParkingSlotCard extends StatelessWidget {
  const ParkingSlotCard({
    required this.code,
    required this.statusLabel,
    this.onTap,
    super.key,
  });

  final String code;
  final String statusLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(code.toString()), Text(statusLabel.toString())],
      ),
    );
  }
}
