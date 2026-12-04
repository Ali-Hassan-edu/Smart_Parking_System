import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/tickets/presentation/providers/parking_ticket_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class QrTicketScreen extends ConsumerWidget {
  const QrTicketScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = bookingId ?? '';
    final ticket = id.isEmpty ? null : ref.watch(ticketProvider(id));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Booking confirmed')),
      body: ticket == null
          ? const Center(child: Text('No booking was selected.'))
          : ticket.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(error.toString())),
              data: (item) => ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  Container(
                    padding: const EdgeInsets.all(AppSpacing.lg),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.border),
                    ),
                    child: Column(
                      children: [
                        const Text('DIGITAL GATE PASS', style: TextStyle(letterSpacing: 1.1, fontSize: 12)),
                        const SizedBox(height: AppSpacing.md),
                        QrImageView(data: item.code, size: 200, backgroundColor: Colors.white),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Booking ${item.bookingId}'),
                  Text('Arrival ${DateTimeUtils.formatDate(item.issuedAt)} · ${DateTimeUtils.formatTime(item.issuedAt)}'),
                  Text('Hold expires ${DateTimeUtils.formatDate(item.expiresAt)} · ${DateTimeUtils.formatTime(item.expiresAt)}'),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'The code is an opaque ticket token. It does not contain personal details.',
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'The day, time, and bay are saved in Notifications. This project has no connected email inbox, so the confirmation stays inside SmartPark.',
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PrimaryButton(
                    label: 'Watch live',
                    onPressed: () => context.go(RoutePaths.parkingGuidance.replaceFirst(':bookingId', id)),
                  ),
                ],
              ),
            ),
    );
  }
}
