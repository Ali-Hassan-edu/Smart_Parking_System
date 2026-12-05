import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/receipts/data/parking_receipt_document.dart';

void main() {
  test(
    'the downloadable demo receipt is a named PDF of the saved transaction',
    () async {
      const receipt = ParkingReceiptDocument(
        reference: 'RCPT/AB-123',
        createdAt: '2026-12-04T16:00:00Z',
        payload: {
          'facilityName': 'SmartPark Central',
          'slotCode': 'A-30',
          'plate': 'DEMO-123',
          'paymentLabel': 'SmartPark Demo Wallet',
          'baseMinor': 11000,
          'surchargeMinor': 1000,
          'totalMinor': 12000,
          'currency': 'PKR',
        },
      );
      expect(receipt.filename, 'SmartPark-RCPT_AB-123.pdf');
      expect(receipt.details, contains(('Bay', 'A-30')));
      expect(receipt.details, contains(('Total', 'PKR 120.00')));
      expect(receipt.details, contains(('Paid with', 'SmartPark Demo Wallet')));
      final pdf = await receipt.toPdf();
      expect(ascii.decode(pdf.take(5).toList()), '%PDF-');
      expect(pdf.length, greaterThan(500));
    },
  );
}
