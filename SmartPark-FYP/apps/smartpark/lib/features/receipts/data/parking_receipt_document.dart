import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';

class ParkingReceiptDocument {
  const ParkingReceiptDocument({
    required this.reference,
    required this.payload,
    this.createdAt,
  });

  final String reference;
  final Map<String, dynamic> payload;
  final Object? createdAt;

  String get filename {
    final safe = reference.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
    return 'SmartPark-${safe.isEmpty ? 'receipt' : safe}.pdf';
  }

  static const disclaimer = 'Demonstration receipt. This is not a tax invoice.';

  List<(String, String)> get details {
    final currency = '${payload['currency'] ?? 'PKR'}';
    String money(String field) => payload[field] == null
        ? '-'
        : minorLabel(payload[field], currency: currency);
    String value(String field) => '${payload[field] ?? '-'}';
    return [
      ('Receipt', reference),
      ('Issued', _date(createdAt)),
      ('Facility', value('facilityName')),
      ('Bay', value('slotCode')),
      ('Booking', value('bookingReference')),
      ('Vehicle', value('plate')),
      ('Parking started', _date(payload['entryAt'])),
      ('Billing cutoff', _date(payload['billingCutoffAt'])),
      ('Exit confirmed', _date(payload['endedAt'])),
      ('Base fee', money('baseMinor')),
      ('Surcharge', money('surchargeMinor')),
      ('Total', money('totalMinor')),
      ('Paid with', '${payload['paymentLabel'] ?? 'SmartPark Demo Wallet'}'),
      ('Payment reference', value('paymentId')),
    ];
  }

  String get totalLabel => _value('Total');

  String _value(String label) => details
      .firstWhere((item) => item.$1 == label, orElse: () => (label, '-'))
      .$2;

  /// The receipt grouped under headings, in display order.
  List<(String, List<(String, String)>)> get sections {
    List<(String, String)> pick(List<String> labels) => [
      for (final label in labels) (label, _value(label)),
    ];
    return [
      ('Visit', pick(['Facility', 'Bay', 'Vehicle', 'Booking'])),
      (
        'Timeline',
        pick(['Parking started', 'Billing cutoff', 'Exit confirmed']),
      ),
      (
        'Payment',
        pick([
          'Base fee',
          'Surcharge',
          'Total',
          'Paid with',
          'Payment reference',
        ]),
      ),
    ];
  }

  Future<Uint8List> toPdf() {
    const navy = PdfColor.fromInt(0xFF021625);
    const teal = PdfColor.fromInt(0xFF147D78);
    const muted = PdfColor.fromInt(0xFF43474C);
    const line = PdfColor.fromInt(0xFFE2E8F0);
    final document = pw.Document();
    document.addPage(
      pw.Page(
        build: (_) => pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.stretch,
          children: [
            pw.Container(
              padding: const pw.EdgeInsets.all(20),
              decoration: const pw.BoxDecoration(
                color: navy,
                borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
              ),
              child: pw.Row(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Expanded(
                    child: pw.Column(
                      crossAxisAlignment: pw.CrossAxisAlignment.start,
                      children: [
                        pw.Text(
                          'SmartPark',
                          style: pw.TextStyle(
                            color: PdfColors.white,
                            fontSize: 22,
                            fontWeight: pw.FontWeight.bold,
                          ),
                        ),
                        pw.SizedBox(height: 4),
                        pw.Text(
                          'Parking receipt  ·  $reference',
                          style: const pw.TextStyle(color: PdfColors.white),
                        ),
                        pw.Text(
                          'Issued ${_date(createdAt)}',
                          style: const pw.TextStyle(color: PdfColors.grey300),
                        ),
                      ],
                    ),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        'TOTAL PAID',
                        style: const pw.TextStyle(
                          color: PdfColors.grey300,
                          fontSize: 9,
                        ),
                      ),
                      pw.Text(
                        totalLabel,
                        style: pw.TextStyle(
                          color: PdfColors.white,
                          fontSize: 20,
                          fontWeight: pw.FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            for (final (heading, rows) in sections) ...[
              pw.SizedBox(height: 18),
              pw.Text(
                heading.toUpperCase(),
                style: pw.TextStyle(
                  color: teal,
                  fontSize: 10,
                  fontWeight: pw.FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
              pw.SizedBox(height: 6),
              for (final (label, value) in rows)
                pw.Container(
                  padding: const pw.EdgeInsets.symmetric(vertical: 6),
                  decoration: const pw.BoxDecoration(
                    border: pw.Border(bottom: pw.BorderSide(color: line)),
                  ),
                  child: pw.Row(
                    children: [
                      pw.Expanded(
                        child: pw.Text(
                          label,
                          style: label == 'Total'
                              ? pw.TextStyle(fontWeight: pw.FontWeight.bold)
                              : const pw.TextStyle(color: muted),
                        ),
                      ),
                      pw.Text(
                        value,
                        style: pw.TextStyle(
                          fontWeight: label == 'Total'
                              ? pw.FontWeight.bold
                              : pw.FontWeight.normal,
                          color: label == 'Total' ? navy : PdfColors.black,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
            pw.Spacer(),
            pw.Text(
              disclaimer,
              textAlign: pw.TextAlign.center,
              style: const pw.TextStyle(color: muted, fontSize: 9),
            ),
          ],
        ),
      ),
    );
    return document.save();
  }

  static String _date(Object? input) {
    final date = DateTime.tryParse('$input');
    if (date == null) return '-';
    return '${DateTimeUtils.formatDate(date)}, ${DateTimeUtils.formatTime(date)}';
  }
}
