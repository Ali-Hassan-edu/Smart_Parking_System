import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ParkingReceiptScreen extends ConsumerWidget {
  const ParkingReceiptScreen({this.receiptId, super.key});

  final String? receiptId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = receiptId ?? '';
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Receipt')),
      body: FutureBuilder<Map<String, dynamic>>(
        future: _load(id),
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError || !snapshot.hasData) {
            return Center(child: Text('${snapshot.error ?? 'Receipt not found.'}'));
          }
          final row = snapshot.data!;
          final payload = Map<String, dynamic>.from(row['payload'] as Map);
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Text('SmartPark', style: Theme.of(context).textTheme.headlineSmall),
              Text('${row['reference_code']}'),
              Text('${payload['facilityName']} · ${payload['slotCode']}'),
              Text('Booking ${payload['bookingReference']}'),
              Text('Vehicle ${payload['plate']}'),
              Text('Entry ${payload['entryAt']}'),
              Text('Billing cutoff ${payload['billingCutoffAt']}'),
              Text('Base ${minorLabel(payload['baseMinor'])}'),
              Text('Surcharge ${minorLabel(payload['surchargeMinor'])}'),
              Text('Total ${minorLabel(payload['totalMinor'])}'),
              Text('${payload['paymentLabel']}'),
              Text('Payment ${payload['paymentId']}'),
              const SizedBox(height: AppSpacing.md),
              const Text('Demonstration receipt. This is not a tax invoice.'),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: 'Download or share PDF',
                onPressed: () => _share(row, payload),
              ),
            ],
          );
        },
      ),
    );
  }

  Future<Map<String, dynamic>> _load(String id) {
    return SupabaseGateway.guard(() async {
      final row = await SupabaseGateway.requireClient()
          .from('receipts')
          .select()
          .eq('id', id)
          .single();
      return Map<String, dynamic>.from(row);
    });
  }

  Future<void> _share(Map<String, dynamic> row, Map<String, dynamic> payload) async {
    final document = pw.Document();
    document.addPage(
      pw.Page(
        build: (context) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Text('SmartPark', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
            pw.Text('Demonstration parking receipt'),
            pw.SizedBox(height: 12),
            pw.Text('Receipt ${row['reference_code']}'),
            pw.Text('${payload['facilityName']} · bay ${payload['slotCode']}'),
            pw.Text('Booking ${payload['bookingReference']}'),
            pw.Text('Vehicle ${payload['plate']}'),
            pw.Text('Entry ${payload['entryAt']}'),
            pw.Text('Billing cutoff ${payload['billingCutoffAt']}'),
            pw.Text('Base ${minorLabel(payload['baseMinor'])}'),
            pw.Text('Surcharge ${minorLabel(payload['surchargeMinor'])}'),
            pw.Text('Total ${minorLabel(payload['totalMinor'])}'),
            pw.Text('${payload['paymentLabel']}'),
            pw.Text('Payment ${payload['paymentId']}'),
            pw.SizedBox(height: 16),
            pw.Text('Not a government tax invoice.'),
          ],
        ),
      ),
    );
    await Printing.sharePdf(
      bytes: await document.save(),
      filename: '${row['reference_code']}.pdf',
    );
  }
}
