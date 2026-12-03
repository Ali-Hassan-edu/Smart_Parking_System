import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/vehicles/presentation/providers/vehicle_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class CreateBookingScreen extends ConsumerStatefulWidget {
  const CreateBookingScreen({super.key});

  @override
  ConsumerState<CreateBookingScreen> createState() =>
      _CreateBookingScreenState();
}

class _CreateBookingScreenState extends ConsumerState<CreateBookingScreen> {
  String? _facilityId;
  String? _slotId;
  String? _vehicleId;
  late DateTime _arrival;
  late DateTime _departure;
  String? _message;
  int? _estimateMinor;

  @override
  void initState() {
    super.initState();
    _arrival = DateTime.now().add(const Duration(hours: 1));
    _departure = _arrival.add(const Duration(hours: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final query = GoRouterState.of(context).uri.queryParameters;
    _facilityId ??= query['facilityId'];
    _slotId ??= query['slotId'];
  }

  Future<void> _pick(bool arrival) async {
    final current = arrival ? _arrival : _departure;
    final date = await showDatePicker(
      context: context,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
      initialDate: current,
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) {
      return;
    }
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    setState(() {
      if (arrival) {
        _arrival = selected;
      } else {
        _departure = selected;
      }
    });
  }

  Future<void> _estimate() async {
    if (_slotId == null || _vehicleId == null) {
      setState(() => _message = 'Choose a slot and vehicle before estimating.');
      return;
    }
    try {
      final amount = await ref.read(quoteBookingProvider).quote(
        slotId: _slotId!,
        vehicleId: _vehicleId!,
        start: _arrival,
        end: _departure,
      );
      setState(() {
        _estimateMinor = amount;
        _message = null;
      });
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _submit() async {
    if (_slotId == null || _vehicleId == null || _facilityId == null) {
      setState(() => _message = 'Choose a facility, slot, and vehicle.');
      return;
    }
    try {
      final booking = await ref
          .read(createBookingProvider)
          .call(
            BookingRequest(
              facilityId: _facilityId!,
              slotId: _slotId!,
              vehicleId: _vehicleId!,
              scheduledStart: _arrival,
              scheduledEnd: _departure,
            ),
          );
      ref.invalidate(myBookingsProvider);
      if (mounted) {
        context.go(RoutePaths.qrTicket.replaceFirst(':bookingId', booking.id));
      }
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilitiesProvider);
    final vehicles = ref.watch(myVehiclesProvider);
    final slots = ref.watch(facilitySlotsProvider(_facilityId ?? ''));
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Review booking')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          facilities.when(
            loading: () => const LinearProgressIndicator(),
            error: (error, _) => Text(error.toString()),
            data: (items) => DropdownButtonFormField<String>(
              key: ValueKey('facility-$_facilityId'),
              isExpanded: true,
              initialValue: items.any((item) => item.id == _facilityId)
                  ? _facilityId
                  : null,
              decoration: const InputDecoration(labelText: 'Facility'),
              items: [
                for (final facility in items)
                  DropdownMenuItem(
                    value: facility.id,
                    child: Text(facility.name, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() {
                _facilityId = value;
                _slotId = null;
              }),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          slots.when(
            loading: () => const SizedBox.shrink(),
            error: (error, _) => Text(error.toString()),
            data: (items) => DropdownButtonFormField<String>(
              key: ValueKey('slot-$_slotId-${items.length}'),
              isExpanded: true,
              initialValue: items.any((item) => item.id == _slotId)
                  ? _slotId
                  : null,
              decoration: const InputDecoration(labelText: 'Parking slot'),
              items: [
                for (final slot in items)
                  DropdownMenuItem(
                    value: slot.id,
                    child: Text('${slot.code} (${slot.type.name})', overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _slotId = value),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          vehicles.when(
            loading: () => const SizedBox.shrink(),
            error: (error, _) => Text(error.toString()),
            data: (items) => DropdownButtonFormField<String>(
              key: ValueKey('vehicle-$_vehicleId'),
              isExpanded: true,
              initialValue: items.any((item) => item.id == _vehicleId)
                  ? _vehicleId
                  : null,
              decoration: const InputDecoration(labelText: 'Vehicle'),
              items: [
                for (final vehicle in items)
                  DropdownMenuItem(
                    value: vehicle.id,
                    child: Text(vehicle.plateNumber, overflow: TextOverflow.ellipsis),
                  ),
              ],
              onChanged: (value) => setState(() => _vehicleId = value),
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Arrival'),
            subtitle: Text(_when(_arrival)),
            onTap: () => _pick(true),
          ),
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('Departure'),
            subtitle: Text(_when(_departure)),
            onTap: () => _pick(false),
          ),
          if (_estimateMinor != null)
            Text('Estimated fee: PKR ${(_estimateMinor! / 100).toStringAsFixed(2)}'),
          if (_message != null)
            Container(
              margin: const EdgeInsets.only(top: AppSpacing.sm),
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.occupied.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(_message!),
            ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(label: 'Show estimate', onPressed: _estimate),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(label: 'Confirm booking', onPressed: _submit),
        ],
      ),
    );
  }
}

String _when(DateTime value) {
  final local = value.toLocal();
  final month = local.month.toString().padLeft(2, '0');
  final day = local.day.toString().padLeft(2, '0');
  final hour = local.hour.toString().padLeft(2, '0');
  final minute = local.minute.toString().padLeft(2, '0');
  return '${local.year}-$month-$day $hour:$minute';
}
