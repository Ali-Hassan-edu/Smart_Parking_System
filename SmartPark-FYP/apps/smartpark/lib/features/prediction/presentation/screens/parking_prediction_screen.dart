import 'package:flutter/material.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/prediction/domain/historical_forecast.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingPredictionScreen extends StatelessWidget {
  const ParkingPredictionScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: Text('Parking prediction')),
      body: ForecastBody(),
    );
  }
}

class ForecastBody extends StatefulWidget {
  const ForecastBody({super.key});

  @override
  State<ForecastBody> createState() => _ForecastBodyState();
}

class _ForecastBodyState extends State<ForecastBody> {
  int? _weekday;
  String? _facilityId;
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = staffRows('occupancy_snapshots', orderBy: 'observed_at', limit: 500);
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return const Center(child: CircularProgressIndicator());
        }
        if (snapshot.hasError) {
          return Center(child: Text('${snapshot.error}'));
        }
        final rows = (snapshot.data ?? []).where((row) {
          return _facilityId == null || row['facility_id'] == _facilityId;
        }).toList();
        final facilities = {for (final row in snapshot.data ?? []) '${row['facility_id']}'};
        final hours = forecastByHour(rows, weekday: _weekday);
        final window = recommendedWindow(hours);
        final peaks = hours.where((hour) => hour.demand == 'high').toList();
        final samples = hours.fold<int>(0, (sum, hour) => sum + hour.samples);
        final demonstration = rows.where((row) => row['source'] == 'demonstration').length;
        return ListView(
          padding: const EdgeInsets.all(AppSpacing.md),
          children: [
            const Text(
              'Historical average by facility, weekday, and hour. This is not a guaranteed reservation and has no accuracy score.',
            ),
            const SizedBox(height: AppSpacing.sm),
            Text('$demonstration of ${rows.length} rows in this view are seeded demonstration history.'),
            const SizedBox(height: AppSpacing.sm),
            DropdownButtonFormField<String?>(
              initialValue: _facilityId,
              decoration: const InputDecoration(labelText: 'Facility'),
              items: [
                const DropdownMenuItem(value: null, child: Text('All facilities')),
                for (final id in facilities) DropdownMenuItem(value: id, child: Text(id)),
              ],
              onChanged: (value) => setState(() => _facilityId = value),
            ),
            const SizedBox(height: AppSpacing.sm),
            Wrap(
              spacing: AppSpacing.sm,
              children: [
                ChoiceChip(label: const Text('All days'), selected: _weekday == null, onSelected: (_) => setState(() => _weekday = null)),
                for (var day = 1; day <= 7; day++)
                  ChoiceChip(
                    label: Text(['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][day - 1]),
                    selected: _weekday == day,
                    onSelected: (_) => setState(() => _weekday = day),
                  ),
              ],
            ),
            const SizedBox(height: AppSpacing.sm),
            if (samples == 0)
              const Text('Insufficient history for this facility and weekday.')
            else ...[
              if (window.isNotEmpty)
                Text(
                  'Recommended visit: ${window.first.hour.toString().padLeft(2, '0')}:00, about ${window.first.available.toStringAsFixed(1)} spaces expected free.',
                ),
              Text(
                peaks.isEmpty
                    ? 'No high-demand hour in this selection.'
                    : 'Peak hours: ${peaks.map((hour) => hour.hour.toString().padLeft(2, '0')).join(', ')}',
              ),
            ],
            const SizedBox(height: AppSpacing.md),
            for (final hour in hours)
              ListTile(
                dense: true,
                title: Text('${hour.hour.toString().padLeft(2, '0')}:00 · ${hour.demand}'),
                subtitle: Text(
                  '${hour.occupied.toStringAsFixed(1)} occupied · ${hour.available.toStringAsFixed(1)} expected free · ${hour.samples} samples',
                ),
              ),
          ],
        );
      },
    );
  }
}
