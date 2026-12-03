import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingHistoryScreen extends ConsumerWidget {
  const ParkingHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final history = ref.watch(parkingHistoryItemsProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Parking history')),
      body: history.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (items) {
          if (items.isEmpty) {
            return const Center(child: Text('Completed sessions will appear here.'));
          }
          return ListView.separated(
            padding: const EdgeInsets.all(AppSpacing.md),
            itemCount: items.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
            itemBuilder: (context, index) {
              final item = items[index];
              final receiptId = item['receiptId']?.toString();
              return ListTile(
                tileColor: AppColors.surface,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
                title: Text('${item['facilityName']} · ${item['slotCode']}'),
                subtitle: Text(
                  '${item['referenceCode']} · ${minorLabel(item['totalMinor'])}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: receiptId == null || receiptId == 'null'
                    ? null
                    : () => context.go(
                        RoutePaths.parkingReceipt.replaceFirst(':receiptId', receiptId),
                      ),
              );
            },
          );
        },
      ),
    );
  }
}
