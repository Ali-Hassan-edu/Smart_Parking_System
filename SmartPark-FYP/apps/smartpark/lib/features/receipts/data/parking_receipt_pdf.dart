import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:smartpark/features/receipts/data/parking_receipt_document.dart';

/// Draws a parking receipt as a one-page PDF. Loaded on demand by
/// [ParkingReceiptDocument.toPdf] so the PDF library stays out of the first download.
class ReceiptPdf {
  const ReceiptPdf(this.receipt);

  final ParkingReceiptDocument receipt;

  Future<Uint8List> build() {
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
                            'Parking receipt  ·  ${receipt.reference}',
                            style: const pw.TextStyle(color: PdfColors.white),
                          ),
                          pw.Text(
                            'Issued ${receipt.issuedLabel}',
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
                          receipt.totalLabel,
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
              for (final (heading, rows) in receipt.sections) ...[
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
                ParkingReceiptDocument.disclaimer,
                textAlign: pw.TextAlign.center,
                style: const pw.TextStyle(color: muted, fontSize: 9),
              ),
            ],
          ),
        ),
      );
      return document.save();
  }
}
