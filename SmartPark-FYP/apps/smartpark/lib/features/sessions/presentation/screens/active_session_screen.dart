import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/features/wallet/presentation/providers/demo_wallet_provider.dart';
import 'package:smartpark/features/sessions/presentation/providers/parking_lifecycle_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ActiveSessionScreen extends ConsumerStatefulWidget {
  const ActiveSessionScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  ConsumerState<ActiveSessionScreen> createState() =>
      _ActiveSessionScreenState();
}

class _ActiveSessionScreenState extends ConsumerState<ActiveSessionScreen> {
  Timer? _clock;
  String? _token;
  bool _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _clock = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _clock?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(activeParkingSessionProvider);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Active parking')),
      body: session.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text(error.toString())),
        data: (item) {
          if (item == null) {
            return const Center(
              child: Text('No active parking session. A reservation is not a session until entry is authorized.'),
            );
          }
          final bookingId = '${item['bookingId']}';
          final phase = '${item['phase']}';
          final paid = '${item['paymentStatus']}' == 'paid';
          final sessionId = '${item['sessionId']}';
          _loadToken(bookingId);
          final started = DateTime.tryParse('${item['parkedAt'] ?? item['startedAt']}')?.toLocal();
          final elapsed = started == null
              ? Duration.zero
              : DateTime.now().difference(started);
          final hours = elapsed.inHours.toString().padLeft(2, '0');
          final minutes = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
          final seconds = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
          return ListView(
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
                    const Text(
                      'DIGITAL GATE PASS',
                      style: TextStyle(letterSpacing: 1.1, fontSize: 12, fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text('${item['facilityName']} · Bay ${item['slotCode']}'),
                    const SizedBox(height: AppSpacing.md),
                    if (_token == null)
                      const Text('The gate token is stored on this device after booking.')
                    else
                      QrImageView(data: _token!, size: 180, backgroundColor: Colors.white),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Reference ${item['referenceCode']}'),
                    Text(
                      paid ? 'Fee paid' : 'Fee not paid yet',
                      style: TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 16,
                        color: paid ? AppColors.available : AppColors.reserved,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(AppSpacing.lg),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  children: [
                    const Text(
                      'SESSION ELAPSED',
                      style: TextStyle(color: AppColors.secondaryContainer, letterSpacing: 1.1, fontSize: 12),
                    ),
                    Text(
                      '$hours:$minutes:$seconds',
                      style: Theme.of(context).textTheme.displaySmall?.copyWith(
                        color: AppColors.onPrimary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              Container(
                padding: const EdgeInsets.all(AppSpacing.md),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AppColors.border),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Slot', style: TextStyle(fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppSpacing.sm),
                    Text('Bay ${item['slotCode']}'),
                    const SizedBox(height: AppSpacing.sm),
                    _Plate(plate: '${item['plate']}'),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      'Wallet ${minorLabel(item['walletBalanceMinor'])}',
                      style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                    ),
                    if (item['quotedAmountMinor'] != null)
                      Text(
                        'Fee ${minorLabel(item['quotedAmountMinor'])}',
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 22,
                          color: AppColors.primary,
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: Text(
                    _error!,
                    style: const TextStyle(color: AppColors.occupied, fontWeight: FontWeight.w700),
                  ),
                ),
              if (phase == 'arriving')
                PrimaryButton(
                  label: _busy ? 'Recording the bay' : 'I am parked in the bay',
                  icon: Icons.local_parking,
                  onPressed: _busy ? null : () => _park(sessionId),
                )
              else if (paid && (phase == 'parked' || phase == 'exiting'))
                PrimaryButton(
                  label: _busy ? 'Leaving' : 'Leave parking',
                  icon: Icons.logout,
                  onPressed: _busy ? null : () => _leave(sessionId),
                )
              else if (phase == 'parked')
                PrimaryButton(
                  label: 'Pay the fee',
                  icon: Icons.payments_outlined,
                  onPressed: () => context.go(
                    RoutePaths.checkout.replaceFirst(':sessionId', sessionId),
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => context.go(
                  RoutePaths.parkingGuidance.replaceFirst(':bookingId', bookingId),
                ),
                child: const Text('Watch live'),
              ),
              const SizedBox(height: AppSpacing.sm),
              OutlinedButton(
                onPressed: () => context.go(
                  RoutePaths.qrTicket.replaceFirst(':bookingId', bookingId),
                ),
                child: const Text('Open pass'),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<void> _park(String sessionId) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(parkingLifecycleApiProvider).parkOwnVehicle(sessionId);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(facilitySlotsProvider);
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _leave(String sessionId) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final result = await ref.read(parkingLifecycleApiProvider).departAfterPayment(sessionId);
      ref.invalidate(activeParkingSessionProvider);
      ref.invalidate(myBookingsProvider);
      ref.invalidate(facilitySlotsProvider);
      ref.invalidate(demoWalletProvider);
      final receiptId = result['receiptId'];
      if (!mounted) {
        return;
      }
      if (receiptId == null || '$receiptId'.isEmpty) {
        context.go(RoutePaths.driverHome);
        return;
      }
      context.go(RoutePaths.parkingReceipt.replaceFirst(':receiptId', '$receiptId'));
    } on ApiException catch (error) {
      setState(() => _error = error.message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  Future<void> _loadToken(String bookingId) async {
    if (_token != null) {
      return;
    }
    final value = await const SecureStorageService().read(
      BookingRemoteDataSource.ticketKey(bookingId),
    );
    if (mounted && value != null && value.isNotEmpty) {
      setState(() => _token = value);
    }
  }
}

class _Plate extends StatelessWidget {
  const _Plate({required this.plate});

  final String plate;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Text(
        plate,
        style: const TextStyle(
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
          color: AppColors.primary,
        ),
      ),
    );
  }
}
