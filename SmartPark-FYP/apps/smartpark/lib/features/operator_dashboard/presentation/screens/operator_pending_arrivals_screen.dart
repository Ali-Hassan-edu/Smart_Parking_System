import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/operator_dashboard/presentation/widgets/operator_booking_feed.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorPendingArrivalsScreen extends StatelessWidget {
  const OperatorPendingArrivalsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Pending arrivals'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 840),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              Text(
                'Confirmed reservations',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: AppSpacing.sm),
              const Text(
                'Reservations appear here as soon as they are booked. Gate entry still requires a valid pass.',
              ),
              const SizedBox(height: AppSpacing.md),
              Align(
                alignment: AlignmentDirectional.centerStart,
                child: OutlinedButton.icon(
                  onPressed: () => context.go(RoutePaths.operatorVerifyTicket),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Verify a ticket'),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              const Card(
                child: Padding(
                  padding: EdgeInsets.all(AppSpacing.md),
                  child: OperatorBookingFeed(confirmedOnly: true),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
