import 'package:excel/excel.dart';
import 'package:flutter/material.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/prediction/domain/historical_forecast.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class AdminReportsScreen extends StatefulWidget {
  const AdminReportsScreen({super.key});

  @override
  State<AdminReportsScreen> createState() => _AdminReportsScreenState();
}

class _AdminReportsScreenState extends State<AdminReportsScreen> {
  String? _message;
  String? _facilityId;
  List<Map<String, dynamic>> _facilities = [];

  @override
  void initState() {
    super.initState();
    staffRows('facilities', columns: 'id, name', orderBy: 'name').then((rows) {
      if (mounted) {
        setState(() => _facilities = rows);
      }
    });
  }

  Future<Map<String, dynamic>?> _operations() async {
    if (_facilityId == null) {
      return null;
    }
    return const StaffOperations().operationalReport(facilityId: _facilityId!);
  }

  Future<List<HourForecast>> _hours() async {
    final rows = await staffRows(
      'occupancy_snapshots',
      orderBy: 'observed_at',
      limit: 400,
    );
    return forecastByHour(rows);
  }

  Future<void> _pdf() async {
    try {
      final hours = await _hours();
      final operations = await _operations();
      final document = pw.Document();
      document.addPage(
        pw.Page(
          build: (context) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text('SmartPark report'),
              pw.Text('Demonstration occupancy is separate from application activity. Not a tax document.'),
              if (operations != null) ...[
                pw.SizedBox(height: 12),
                pw.Text('Completed sessions ${operations['completedSessions']}'),
                pw.Text('Simulated revenue minor ${operations['revenueMinor']}'),
                pw.Text('Bookings ${operations['bookings']}'),
                pw.Text('Average minutes ${operations['averageDurationMinutes']}'),
                pw.Text('Occupied bays ${operations['occupiedBays']} of ${operations['totalBays']}'),
                pw.Text('Sensor health ${operations['sensorHealth']}'),
                pw.Text('Demonstration snapshots ${operations['demonstrationSnapshots']}'),
                pw.Text('Other observations ${operations['observedSnapshots']}'),
              ],
              pw.SizedBox(height: 12),
              for (final hour in hours.where((item) => item.samples > 0))
                pw.Text(
                  '${hour.hour.toString().padLeft(2, '0')}:00 occupied ${hour.occupied.toStringAsFixed(1)} free ${hour.available.toStringAsFixed(1)} source demonstration average',
                ),
            ],
          ),
        ),
      );
      await Printing.sharePdf(bytes: await document.save(), filename: 'smartpark-report.pdf');
      setState(() => _message = 'PDF export opened.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  Future<void> _excel() async {
    try {
    final hours = await _hours();
    final operations = await _operations();
    final workbook = Excel.createExcel();
    final operationsSheet = workbook['Operations'];
    operationsSheet.appendRow([
      TextCellValue('completed_sessions'),
      TextCellValue('revenue_minor'),
      TextCellValue('bookings'),
      TextCellValue('average_minutes'),
      TextCellValue('occupied_bays'),
      TextCellValue('total_bays'),
      TextCellValue('demonstration_snapshots'),
      TextCellValue('observed_snapshots'),
    ]);
    if (operations != null) {
      operationsSheet.appendRow([
        TextCellValue('${operations['completedSessions']}'),
        TextCellValue('${operations['revenueMinor']}'),
        TextCellValue('${operations['bookings']}'),
        TextCellValue('${operations['averageDurationMinutes']}'),
        TextCellValue('${operations['occupiedBays']}'),
        TextCellValue('${operations['totalBays']}'),
        TextCellValue('${operations['demonstrationSnapshots']}'),
        TextCellValue('${operations['observedSnapshots']}'),
      ]);
    }
    final sheet = workbook['Occupancy'];
    sheet.appendRow([TextCellValue('hour'), TextCellValue('occupied'), TextCellValue('available'), TextCellValue('samples')]);
    for (final hour in hours) {
      sheet.appendRow([
        IntCellValue(hour.hour),
        DoubleCellValue(hour.occupied),
        DoubleCellValue(hour.available),
        IntCellValue(hour.samples),
      ]);
    }
    workbook.save(fileName: 'smartpark-report.xlsx');
    setState(() => _message = 'Excel export requested.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Reports')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('Choose a facility to include completed sessions, simulated revenue, booking counts, duration, bay use, and sensor health. The hourly rows remain the seeded demonstration average.'),
          const SizedBox(height: AppSpacing.md),
          DropdownButtonFormField<String>(
            initialValue: _facilities.any((item) => item['id'] == _facilityId) ? _facilityId : null,
            decoration: const InputDecoration(labelText: 'Facility'),
            items: [
              for (final item in _facilities)
                DropdownMenuItem(value: '${item['id']}', child: Text('${item['name']}')),
            ],
            onChanged: (value) => setState(() => _facilityId = value),
          ),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: 'Export PDF', onPressed: _pdf),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(label: 'Export Excel', onPressed: _excel),
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }
}
