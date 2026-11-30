import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class KpiCard extends StatelessWidget {
  const KpiCard({
    required this.label,
    required this.value,
    this.onTap,
    super.key,
  });

  final String label;
  final String value;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [Text(label.toString()), Text(value.toString())],
      ),
    );
  }
}
