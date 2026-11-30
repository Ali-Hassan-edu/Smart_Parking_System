import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/dev_tools/presentation/models/screen_preview_entry.dart';
import 'package:smartpark/features/dev_tools/presentation/widgets/development_role_selector.dart';
import 'package:smartpark/features/dev_tools/presentation/widgets/screen_preview_card.dart';
import 'package:smartpark/features/dev_tools/screen_registry.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';
import 'package:smartpark/shared/widgets/common/section_header.dart';
import 'package:smartpark/shared/widgets/inputs/search_field.dart';

class ScreenGalleryScreen extends StatefulWidget {
  const ScreenGalleryScreen({super.key});

  @override
  State<ScreenGalleryScreen> createState() => _ScreenGalleryScreenState();
}

class _ScreenGalleryScreenState extends State<ScreenGalleryScreen> {
  String _query = '';

  static const groupOrder = <String>[
    'Authentication',
    'Driver',
    'Parking',
    'Bookings',
    'Sessions',
    'Payments',
    'Wallet',
    'Profile',
    'Administrator',
    'Operator',
    'Simulation',
    'Analytics',
    'Sensor Health',
    'Settings',
    'Dialogs and alternative states',
  ];

  @override
  Widget build(BuildContext context) {
    final query = _query.trim().toLowerCase();
    final visible = screenPreviewEntries.where((entry) {
      if (query.isEmpty) {
        return true;
      }
      return entry.title.toLowerCase().contains(query) ||
          entry.group.toLowerCase().contains(query) ||
          entry.location.toLowerCase().contains(query);
    });
    final grouped = <String, List<ScreenPreviewEntry>>{};
    for (final entry in visible) {
      grouped.putIfAbsent(entry.group, () => <ScreenPreviewEntry>[]).add(entry);
    }
    final ordered = [
      ...groupOrder.where(grouped.containsKey),
      ...grouped.keys.where((group) => !groupOrder.contains(group)),
    ];
    return Scaffold(
      appBar: AppBar(title: const Text('Screen gallery')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const DevelopmentRoleSelector(),
          const SizedBox(height: AppSpacing.md),
          SearchField(
            hint: 'Search screens',
            onChanged: (value) => setState(() => _query = value),
          ),
          for (final group in ordered) ...[
            SectionHeader(title: group),
            for (final entry in grouped[group]!)
              ScreenPreviewCard(entry: entry),
          ],
        ],
      ),
    );
  }
}

class ScreenPreviewPage extends StatelessWidget {
  const ScreenPreviewPage({required this.screenId, super.key});

  final String screenId;

  @override
  Widget build(BuildContext context) {
    final entry = screenById(screenId);
    if (entry == null) {
      return const PlaceholderScreen(
        feature: 'Developer tools',
        title: 'Unknown screen',
      );
    }
    return entry.builder(context);
  }
}
