import 'dart:typed_data';

import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/receipts/data/parking_receipt_pdf.dart' deferred as receipt_pdf;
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

  /// Builds the PDF. The PDF library is downloaded only when a receipt is saved.
  Future<Uint8List> toPdf() async {
    await receipt_pdf.loadLibrary();
    return receipt_pdf.ReceiptPdf(this).build();
  }

  String get issuedLabel => _date(createdAt);

  static String _date(Object? input) {
    final date = DateTime.tryParse('$input');
    if (date == null) return '-';
    return '${DateTimeUtils.formatDate(date)}, ${DateTimeUtils.formatTime(date)}';
  }
}
