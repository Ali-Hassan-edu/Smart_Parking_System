import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class NotificationCard extends StatelessWidget {
  const NotificationCard({
    required this.title,
    this.subtitle,
    this.onTap,
    super.key,
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title.toString()),
          if (subtitle != null) Text(subtitle!),
        ],
      ),
    );
  }
}
