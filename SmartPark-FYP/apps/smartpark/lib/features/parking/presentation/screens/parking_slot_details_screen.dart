import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingSlotDetailsScreen extends ConsumerStatefulWidget {
  const ParkingSlotDetailsScreen({this.slotId, super.key});

  final String? slotId;

  @override
  ConsumerState<ParkingSlotDetailsScreen> createState() => _ParkingSlotDetailsScreenState();
}

class _ParkingSlotDetailsScreenState extends ConsumerState<ParkingSlotDetailsScreen> {
  late DateTime _day;
  Future<Map<String, dynamic>>? _slot;
  Future<List<Map<String, dynamic>>>? _windows;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _day = DateTime(now.year, now.month, now.day);
    _load();
  }

  void _load() {
    final id = widget.slotId;
    if (id == null || id.isEmpty) {
      return;
    }
    _slot = SupabaseGateway.guard(() async {
      final row = await SupabaseGateway.requireClient()
          .from('parking_slots')
          .select('id, code, slot_type, facility_id, physical_occupancy, operational_availability')
          .eq('id', id)
          .single();
      return Map<String, dynamic>.from(row);
    });
    final day = '${_day.year.toString().padLeft(4, '0')}-${_day.month.toString().padLeft(2, '0')}-${_day.day.toString().padLeft(2, '0')}';
    _windows = SupabaseGateway.guard(() async {
      final rows = await SupabaseGateway.requireClient().rpc(
        'bay_day_windows',
        params: {'p_slot_id': id, 'p_day': day},
      );
      if (rows is! List) {
        return <Map<String, dynamic>>[];
      }
      return [for (final row in rows) Map<String, dynamic>.from(row as Map)];
    });
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.slotId;
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Bay schedule')),
      body: id == null || id.isEmpty
          ? const Center(child: Text('Choose a bay from the parking list.'))
          : FutureBuilder<Map<String, dynamic>>(
              future: _slot,
              builder: (context, slotSnap) {
                if (slotSnap.connectionState != ConnectionState.done) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (slotSnap.hasError) {
                  final error = slotSnap.error;
                  return Center(child: Text(error is ApiException ? error.message : '$error'));
                }
                final slot = slotSnap.data ?? {};
                return ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text('${slot['code']}', style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 4),
                    Text('${slot['slot_type']} · now ${slot['physical_occupancy']} · ${slot['operational_availability']}'),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        IconButton(
                          onPressed: () => setState(() {
                            _day = _day.subtract(const Duration(days: 1));
                            _load();
                          }),
                          icon: const Icon(Icons.chevron_left),
                        ),
                        Expanded(
                          child: Text(
                            '${_day.year}-${_day.month.toString().padLeft(2, '0')}-${_day.day.toString().padLeft(2, '0')}',
                            textAlign: TextAlign.center,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                        ),
                        IconButton(
                          onPressed: () => setState(() {
                            _day = _day.add(const Duration(days: 1));
                            _load();
                          }),
                          icon: const Icon(Icons.chevron_right),
                        ),
                      ],
                    ),
                    const Text(
                      'Amber blocks are reserved. Other hours that day stay open unless the bay is closed or occupied for that window.',
                      style: TextStyle(color: AppColors.secondaryText),
                    ),
                    const SizedBox(height: 12),
                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _windows,
                      builder: (context, windowSnap) {
                        final windows = windowSnap.data ?? const <Map<String, dynamic>>[];
                        if (windowSnap.connectionState != ConnectionState.done) {
                          return const LinearProgressIndicator();
                        }
                        if (windows.isEmpty) {
                          return const Text('No reservation overlaps this day.');
                        }
                        return Column(
                          children: [
                            for (final window in windows)
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF4DE),
                                  borderRadius: BorderRadius.circular(8),
                                  border: const Border(left: BorderSide(color: AppColors.reserved, width: 4)),
                                ),
                                child: Text('${_clock(window['starts_at'])} – ${_clock(window['ends_at'])} reserved'),
                              ),
                          ],
                        );
                      },
                    ),
                    const SizedBox(height: 16),
                    PrimaryButton(
                      label: 'Book this bay',
                      onPressed: () => context.go(
                        '${RoutePaths.createBooking}?facilityId=${slot['facility_id']}&slotId=${slot['id']}',
                      ),
                    ),
                  ],
                );
              },
            ),
    );
  }

  String _clock(Object? value) {
    final parsed = DateTime.tryParse('$value')?.toLocal();
    if (parsed == null) {
      return '';
    }
    final hour = parsed.hour.toString().padLeft(2, '0');
    final minute = parsed.minute.toString().padLeft(2, '0');
    return '$hour:$minute';
  }
}
