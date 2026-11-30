import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class ScreenPreviewCard extends StatelessWidget {
  const ScreenPreviewCard({required this.entry, super.key});

  final ScreenPreviewEntry entry;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: () => context.go(entry.location),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(entry.title, style: Theme.of(context).textTheme.titleMedium),
          Text(entry.location),
        ],
      ),
    );
  }
}
