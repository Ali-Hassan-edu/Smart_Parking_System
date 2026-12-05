import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/slot_type.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/bookings/presentation/providers/booking_provider.dart';
import 'package:smartpark/features/facilities/presentation/providers/parking_facility_provider.dart';
import 'package:smartpark/features/parking/domain/entities/parking_slot.dart';
import 'package:smartpark/features/parking/presentation/providers/parking_slot_provider.dart';
import 'package:smartpark/features/vehicles/domain/entities/vehicle.dart';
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
  final List<String?> _vehicleIds = [null];
  late DateTime _arrival;
  late DateTime _departure;
  String? _message;
  int? _estimateMinor;
  bool _saving = false;
  bool _quoting = false;
  bool _arriveNow = false;
  bool _readLink = false;

  @override
  void initState() {
    super.initState();
    _arrival = DateTime.now().add(const Duration(hours: 1));
    _departure = _arrival.add(const Duration(hours: 1));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_readLink) return;
    _readLink = true;
    final query = GoRouterState.of(context).uri.queryParameters;
    _facilityId = query['facilityId'];
    _slotId = query['slotId'];
    _arriveNow = query['arrival'] == 'now';
  }

  bool get _locked => _saving || _quoting;

  void _edit(VoidCallback change) {
    setState(() {
      change();
      _estimateMinor = null;
      _message = null;
    });
  }

  Future<void> _pick(bool arrival) async {
    final current = arrival ? _arrival : _departure;
    final now = DateTime.now();
    final last = now.add(const Duration(days: 30));
    final date = await showDatePicker(
      context: context,
      firstDate: now,
      lastDate: last,
      initialDate: current.isBefore(now)
          ? now
          : (current.isAfter(last) ? last : current),
    );
    if (date == null || !mounted) {
      return;
    }
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null || !mounted) {
      return;
    }
    final selected = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
    _edit(() {
      if (arrival) {
        _arrival = selected;
        if (!_departure.isAfter(selected)) {
          _departure = selected.add(const Duration(hours: 1));
        }
      } else {
        _departure = selected;
      }
    });
  }

  Future<void> _confirm({
    required String? facilityId,
    required ParkingSlot? preferred,
    required List<ParkingSlot> slots,
    required List<Vehicle> vehicles,
    bool estimate = false,
  }) async {
    if (_locked) return;
    final selected = _vehicleIds.whereType<String>().toList();
    if (facilityId == null || slots.isEmpty) {
      setState(
        () => _message = 'Choose an open parking facility with published bays.',
      );
      return;
    }
    if (selected.length != _vehicleIds.length ||
        selected.toSet().length != selected.length ||
        selected.any((id) => !vehicles.any((vehicle) => vehicle.id == id))) {
      setState(
        () => _message = 'Choose a different registered vehicle for every bay.',
      );
      return;
    }
    if (preferred != null &&
        !_fits(
          vehicles.firstWhere((item) => item.id == selected.first),
          preferred,
        )) {
      setState(
        () => _message = 'Choose a compatible vehicle for ${preferred.code}.',
      );
      return;
    }
    final now = DateTime.now();
    final start = _arriveNow ? now.add(const Duration(minutes: 2)) : _arrival;
    final end = _arriveNow ? start.add(const Duration(hours: 1)) : _departure;
    if (start.isBefore(now) || !end.isAfter(start)) {
      setState(
        () => _message = 'Choose a future arrival and a departure after it.',
      );
      return;
    }
    setState(() {
      _saving = !estimate;
      _quoting = estimate;
      _message = null;
    });
    try {
      final api = ref.read(quoteBookingProvider);
      if (estimate) {
        final amounts = await Future.wait([
          for (final id in selected)
            api.quote(
              slotId: slots.first.id,
              vehicleId: id,
              start: start,
              end: end,
            ),
        ]);
        if (mounted) {
          setState(() => _estimateMinor = amounts.reduce((a, b) => a + b));
        }
        return;
      }
      final ids = await api.reserveBays(
        facilityId: facilityId,
        vehicleIds: selected,
        preferredSlotId: preferred?.id,
        start: start,
        end: end,
      );
      if (mounted) {
        ref.invalidate(myBookingsProvider);
        ref.invalidate(facilitySlotsProvider(facilityId));
        context.go(
          Uri(
            path: RoutePaths.reviewBooking,
            queryParameters: {'bookingId': ids},
          ).toString(),
        );
      }
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } catch (_) {
      if (mounted) {
        ref.invalidate(myBookingsProvider);
        setState(
          () => _message = estimate
              ? 'Could not load an estimate. Check your connection and retry.'
              : 'Could not verify the reservation. Check My bookings before trying again.',
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
          _quoting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final facilities = ref.watch(facilitiesProvider);
    final active = facilities.valueOrNull
        ?.where((item) => item.isActive)
        .toList();
    final facilityId = active?.any((item) => item.id == _facilityId) == true
        ? _facilityId
        : (active?.length == 1 ? active!.single.id : null);
    final vehicleState = ref.watch(myVehiclesProvider);
    final vehicles = vehicleState.valueOrNull ?? const <Vehicle>[];
    final slotState = facilityId == null
        ? null
        : ref.watch(facilitySlotsProvider(facilityId));
    final slots = slotState?.valueOrNull ?? const <ParkingSlot>[];
    final preferred = slots.where((slot) => slot.id == _slotId).firstOrNull;
    final quantity = _vehicleIds.length;
    final maximum = vehicles.length < slots.length
        ? vehicles.length
        : slots.length;
    final waiting =
        facilities.isLoading ||
        vehicleState.isLoading ||
        slotState?.isLoading == true;
    final failed =
        facilities.hasError ||
        vehicleState.hasError ||
        slotState?.hasError == true;
    final canSubmit =
        !_locked &&
        !failed &&
        facilityId != null &&
        slots.isNotEmpty &&
        (_slotId == null || preferred != null) &&
        quantity <= maximum;
    final theme = Theme.of(context);
    final facilityName = active
        ?.where((item) => item.id == facilityId)
        .firstOrNull
        ?.name;
    var order = 0;
    Widget step(Widget child) =>
        StaggeredEntrance(index: order++, child: child);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Reserve parking'),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.md,
              AppSpacing.sm,
              AppSpacing.md,
              AppSpacing.lg * 2,
            ),
            children: [
              step(
                HeroBanner(
                  eyebrow: 'Plan your visit',
                  title: facilityName ?? 'Reserve a bay',
                  subtitle:
                      'One bay per vehicle. Each gets its own gate pass and is paid at exit.',
                  icon: Icons.event_available_outlined,
                  trailing: _BayCountBadge(count: slots.length),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 220),
                child: waiting
                    ? const Padding(
                        padding: EdgeInsets.only(top: AppSpacing.md),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(4)),
                          child: LinearProgressIndicator(minHeight: 3),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
              if (failed)
                Padding(
                  padding: const EdgeInsets.only(top: AppSpacing.md),
                  child: _Banner(
                    icon: Icons.cloud_off_outlined,
                    color: AppColors.occupied,
                    text: 'Could not load booking options.',
                    action: TextButton(
                      onPressed: () {
                        ref.invalidate(facilitiesProvider);
                        ref.invalidate(myVehiclesProvider);
                        if (facilityId != null) {
                          ref.invalidate(facilitySlotsProvider(facilityId));
                        }
                      },
                      child: const Text('Retry'),
                    ),
                  ),
                ),
              const SizedBox(height: AppSpacing.lg),
              step(
                SectionCard(
                  title: 'Where',
                  icon: Icons.location_on_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (active?.isEmpty == true)
                        const Text('No facilities are accepting reservations.'),
                      if (active?.isNotEmpty == true)
                        DropdownButtonFormField<String>(
                          key: ValueKey(facilityId),
                          isExpanded: true,
                          initialValue: facilityId,
                          borderRadius: BorderRadius.circular(16),
                          icon: const Icon(Icons.expand_more_rounded),
                          decoration: const InputDecoration(
                            labelText: 'Facility',
                            prefixIcon: Icon(Icons.local_parking_rounded),
                          ),
                          items: [
                            for (final item in active!)
                              DropdownMenuItem(
                                value: item.id,
                                child: Text(
                                  item.name,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                          ],
                          onChanged: _locked
                              ? null
                              : (id) => _edit(() {
                                  _facilityId = id;
                                  _slotId = null;
                                }),
                        ),
                      if (facilityId != null && !waiting && slots.isEmpty)
                        const Padding(
                          padding: EdgeInsets.only(top: 12),
                          child: Text('This facility has no published bays.'),
                        ),
                      AnimatedSize(
                        duration: const Duration(milliseconds: 220),
                        child: _slotId == null
                            ? const SizedBox(width: double.infinity)
                            : Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _Banner(
                                  icon: Icons.push_pin_outlined,
                                  color: AppColors.accent,
                                  text: preferred == null
                                      ? (waiting
                                            ? 'Loading the selected bay…'
                                            : 'This bay is no longer listed. Let SmartPark assign one.')
                                      : 'First bay ${preferred.code}. Extra bays are assigned automatically.',
                                  action: TextButton(
                                    onPressed: _locked
                                        ? null
                                        : () => _edit(() => _slotId = null),
                                    child: const Text('Auto-assign'),
                                  ),
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              step(
                SectionCard(
                  title: 'Vehicles and bays',
                  icon: Icons.directions_car_outlined,
                  trailing: _Stepper(
                    value: quantity,
                    canDecrease: !_locked && quantity > 1,
                    canIncrease: !_locked && quantity < maximum,
                    onDecrease: () => _edit(_vehicleIds.removeLast),
                    onIncrease: () => _edit(() => _vehicleIds.add(null)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      AnimatedSize(
                        duration: const Duration(milliseconds: 260),
                        curve: Curves.easeOutCubic,
                        alignment: Alignment.topCenter,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            for (
                              var index = 0;
                              index < quantity && vehicles.isNotEmpty;
                              index++
                            )
                              StaggeredEntrance(
                                key: ValueKey('vehicle-row-$index'),
                                index: 0,
                                child: _vehicleField(
                                  index,
                                  vehicles,
                                  preferred,
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (vehicles.isEmpty && !waiting)
                        const Padding(
                          padding: EdgeInsets.only(top: 4),
                          child: Text('Register a vehicle before reserving.'),
                        )
                      else if (quantity >= vehicles.length && !waiting)
                        const Padding(
                          padding: EdgeInsets.only(top: 10),
                          child: Text(
                            'Add another registered vehicle to reserve another bay.',
                            style: TextStyle(color: AppColors.secondaryText),
                          ),
                        ),
                      if (vehicles.isEmpty || quantity >= vehicles.length)
                        Align(
                          alignment: Alignment.centerLeft,
                          child: TextButton.icon(
                            onPressed: _locked
                                ? null
                                : () => context.push(RoutePaths.addVehicle),
                            icon: const Icon(Icons.add_circle_outline),
                            label: const Text('Add a vehicle'),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              step(
                SectionCard(
                  title: 'When',
                  icon: Icons.schedule_outlined,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _Segmented(
                        left: 'Arrive now',
                        right: 'Choose a time',
                        rightSelected: !_arriveNow,
                        onChanged: _locked
                            ? null
                            : (right) => _edit(() => _arriveNow = !right),
                      ),
                      const SizedBox(height: 14),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        transitionBuilder: (child, animation) => FadeTransition(
                          opacity: animation,
                          child: SizeTransition(
                            sizeFactor: animation,
                            axisAlignment: -1,
                            child: child,
                          ),
                        ),
                        child: _arriveNow
                            ? const _Banner(
                                key: ValueKey('now'),
                                icon: Icons.bolt_rounded,
                                color: AppColors.reserved,
                                text:
                                    'Reserves one hour starting in about two minutes.',
                              )
                            : Row(
                                key: const ValueKey('times'),
                                children: [
                                  for (final item in [
                                    (true, 'Arrival', _arrival),
                                    (false, 'Departure', _departure),
                                  ]) ...[
                                    Expanded(
                                      child: _TimeTile(
                                        icon: item.$1
                                            ? Icons.login_rounded
                                            : Icons.logout_rounded,
                                        label: item.$2,
                                        date: DateTimeUtils.formatDate(item.$3),
                                        time: DateTimeUtils.formatTime(item.$3),
                                        onTap: _locked
                                            ? null
                                            : () => _pick(item.$1),
                                      ),
                                    ),
                                    if (item.$1) const SizedBox(width: 10),
                                  ],
                                ],
                              ),
                      ),
                      const SizedBox(height: 12),
                      const Row(
                        children: [
                          Icon(
                            Icons.info_outline,
                            size: 16,
                            color: AppColors.secondaryText,
                          ),
                          SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'Present each pass within 15 minutes after the scheduled arrival.',
                              style: TextStyle(
                                color: AppColors.secondaryText,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 280),
                curve: Curves.easeOutCubic,
                child: _estimateMinor == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: _EstimateCard(
                          amountMinor: _estimateMinor!,
                          bays: quantity,
                        ),
                      ),
              ),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 220),
                child: _message == null
                    ? const SizedBox(width: double.infinity)
                    : Padding(
                        key: ValueKey(_message),
                        padding: const EdgeInsets.only(top: AppSpacing.md),
                        child: Semantics(
                          liveRegion: true,
                          child: _Banner(
                            icon: Icons.error_outline,
                            color: theme.colorScheme.error,
                            text: _message!,
                          ),
                        ),
                      ),
              ),
              const SizedBox(height: AppSpacing.lg),
              step(
                Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: PressableScale(
                        onTap: canSubmit ? () {} : null,
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(52),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          onPressed: canSubmit
                              ? () => _confirm(
                                  facilityId: facilityId,
                                  preferred: preferred,
                                  slots: slots,
                                  vehicles: vehicles,
                                  estimate: true,
                                )
                              : null,
                          icon: _quoting
                              ? const SizedBox.square(
                                  dimension: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Icon(Icons.calculate_outlined, size: 18),
                          label: Text(_quoting ? 'Calculating…' : 'Estimate'),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 3,
                      child: PressableScale(
                        onTap: canSubmit ? () {} : null,
                        child: SizedBox(
                          height: 52,
                          child: PrimaryButton(
                            label: _saving
                                ? 'Reserving…'
                                : 'Reserve $quantity ${quantity == 1 ? 'bay' : 'bays'}',
                            icon: Icons.check_circle_outline,
                            isLoading: _saving,
                            onPressed: canSubmit
                                ? () => _confirm(
                                    facilityId: facilityId,
                                    preferred: preferred,
                                    slots: slots,
                                    vehicles: vehicles,
                                  )
                                : null,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _vehicleField(
    int index,
    List<Vehicle> vehicles,
    ParkingSlot? preferred,
  ) {
    final options = vehicles
        .where(
          (item) =>
              (index != 0 || preferred == null || _fits(item, preferred)) &&
              (!_vehicleIds.contains(item.id) || _vehicleIds[index] == item.id),
        )
        .toList();
    final selected = options.any((item) => item.id == _vehicleIds[index])
        ? _vehicleIds[index]
        : null;
    return Padding(
      padding: EdgeInsets.only(top: index == 0 ? 0 : AppSpacing.md),
      child: DropdownButtonFormField<String>(
        key: ValueKey('vehicle-$index-$selected'),
        isExpanded: true,
        initialValue: selected,
        borderRadius: BorderRadius.circular(16),
        icon: const Icon(Icons.expand_more_rounded),
        decoration: InputDecoration(
          labelText: 'Bay ${index + 1} · vehicle',
          prefixIcon: Padding(
            padding: const EdgeInsets.all(10),
            child: CircleAvatar(
              radius: 12,
              backgroundColor: AppColors.primary,
              child: Text(
                '${index + 1}',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
        ),
        items: [
          for (final item in options)
            DropdownMenuItem(
              value: item.id,
              child: Row(
                children: [
                  Icon(
                    item.type == VehicleType.motorcycle
                        ? Icons.two_wheeler
                        : (item.type == VehicleType.ev
                              ? Icons.electric_car
                              : Icons.directions_car_filled),
                    size: 18,
                    color: AppColors.secondary,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${item.plateNumber} · ${item.type.name}',
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
        ],
        onChanged: _locked
            ? null
            : (id) => _edit(() => _vehicleIds[index] = id),
      ),
    );
  }

  bool _fits(Vehicle vehicle, ParkingSlot slot) => switch (slot.type) {
    SlotType.motorcycle => vehicle.type == VehicleType.motorcycle,
    SlotType.ev => vehicle.type == VehicleType.ev,
    SlotType.car =>
      vehicle.type == VehicleType.car || vehicle.type == VehicleType.ev,
    SlotType.accessible || SlotType.vip => false,
  };
}

class _BayCountBadge extends StatelessWidget {
  const _BayCountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        children: [
          AnimatedNumber(
            value: count.toDouble(),
            format: (v) => v.round().toString(),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),
          const Text(
            'bays',
            style: TextStyle(color: AppColors.secondaryContainer, fontSize: 11),
          ),
        ],
      ),
    );
  }
}

class _Stepper extends StatelessWidget {
  const _Stepper({
    required this.value,
    required this.canDecrease,
    required this.canIncrease,
    required this.onDecrease,
    required this.onIncrease,
  });

  final int value;
  final bool canDecrease;
  final bool canIncrease;
  final VoidCallback onDecrease;
  final VoidCallback onIncrease;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _RoundButton(
            icon: Icons.remove_rounded,
            tooltip: 'Remove a bay',
            onTap: canDecrease ? onDecrease : null,
          ),
          SizedBox(
            width: 34,
            child: Center(
              child: SlideSwitcher(
                child: Text(
                  '$value',
                  key: ValueKey(value),
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ),
          ),
          _RoundButton(
            icon: Icons.add_rounded,
            tooltip: 'Add a bay',
            onTap: canIncrease ? onIncrease : null,
          ),
        ],
      ),
    );
  }
}

class _RoundButton extends StatelessWidget {
  const _RoundButton({required this.icon, required this.tooltip, this.onTap});

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    return PressableScale(
      onTap: onTap,
      scale: 0.85,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: enabled ? AppColors.primary : AppColors.outlineVariant,
          shape: const CircleBorder(),
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox.square(
              dimension: 32,
              child: Icon(icon, size: 18, color: Colors.white),
            ),
          ),
        ),
      ),
    );
  }
}

class _Segmented extends StatelessWidget {
  const _Segmented({
    required this.left,
    required this.right,
    required this.rightSelected,
    required this.onChanged,
  });

  final String left;
  final String right;
  final bool rightSelected;
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 46,
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Stack(
        children: [
          AnimatedAlign(
            duration: const Duration(milliseconds: 260),
            curve: Curves.easeOutCubic,
            alignment: rightSelected
                ? Alignment.centerRight
                : Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: 0.5,
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: BorderRadius.circular(11),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x33021625),
                      blurRadius: 8,
                      offset: Offset(0, 3),
                    ),
                  ],
                ),
              ),
            ),
          ),
          Row(
            children: [
              for (final (isRight, label) in [(false, left), (true, right)])
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: isRight == rightSelected,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: onChanged == null
                          ? null
                          : () => onChanged!(isRight),
                      child: Center(
                        child: AnimatedDefaultTextStyle(
                          duration: const Duration(milliseconds: 200),
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 13,
                            color: isRight == rightSelected
                                ? Colors.white
                                : AppColors.primaryText,
                          ),
                          child: Text(label),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TimeTile extends StatelessWidget {
  const _TimeTile({
    required this.icon,
    required this.label,
    required this.date,
    required this.time,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final String date;
  final String time;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: Material(
        color: AppColors.surfaceLow,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: AppColors.secondary),
                    const SizedBox(width: 6),
                    Text(
                      label.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 11,
                        letterSpacing: 1,
                        fontWeight: FontWeight.w800,
                        color: AppColors.secondary,
                      ),
                    ),
                    const Spacer(),
                    const Icon(
                      Icons.edit_calendar_outlined,
                      size: 16,
                      color: AppColors.outline,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                SlideSwitcher(
                  child: Text(
                    time,
                    key: ValueKey(time),
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                Text(
                  date,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EstimateCard extends StatelessWidget {
  const _EstimateCard({required this.amountMinor, required this.bays});

  final int amountMinor;
  final int bays;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFFE6FBF8), Color(0xFFD3F4EF)],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
      ),
      child: Row(
        children: [
          const Icon(Icons.receipt_long_outlined, color: AppColors.secondary),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ESTIMATED TOTAL',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 1.2,
                    fontWeight: FontWeight.w800,
                    color: AppColors.secondary,
                  ),
                ),
                Text(
                  'For $bays ${bays == 1 ? 'bay' : 'bays'} · charged at exit',
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.secondaryText,
                  ),
                ),
              ],
            ),
          ),
          AnimatedNumber(
            value: amountMinor / 100,
            format: (v) => 'PKR ${v.toStringAsFixed(0)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.icon,
    required this.color,
    required this.text,
    this.action,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String text;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        children: [
          Icon(icon, size: 18, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(fontSize: 13, height: 1.3),
            ),
          ),
          ?action,
        ],
      ),
    );
  }
}
