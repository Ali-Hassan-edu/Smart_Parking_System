import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/tickets/presentation/providers/parking_ticket_provider.dart';

class QrTicketScreen extends ConsumerWidget {
  const QrTicketScreen({this.bookingId, super.key});

  final String? bookingId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = bookingId ?? '';
    final ticket = id.isEmpty ? null : ref.watch(ticketProvider(id));
    return Scaffold(
      appBar: AppBar(title: const Text('QR ticket')),
      body: ticket == null
          ? const Center(child: Text('No booking was selected.'))
          : ticket.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (error, _) => Center(child: Text(error.toString())),
              data: (item) => ListView(
                padding: const EdgeInsets.all(AppSpacing.lg),
                children: [
                  Center(
                    child: QrImageView(
                      data: item.code,
                      size: 220,
                      backgroundColor: Colors.white,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  Text('Booking ${item.bookingId}'),
                  Text('Arrival ${item.issuedAt.toLocal()}'),
                  Text('Hold expires ${item.expiresAt.toLocal()}'),
                  const SizedBox(height: AppSpacing.sm),
                  const Text(
                    'The code is an opaque ticket token. It does not contain personal details.',
                  ),
                ],
              ),
            ),
    );
  }
}
