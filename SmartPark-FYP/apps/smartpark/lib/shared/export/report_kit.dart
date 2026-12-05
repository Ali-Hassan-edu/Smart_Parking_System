import 'dart:typed_data';

import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/export/report_render.dart' deferred as render;

/// Shared look for every SmartPark PDF and Excel export: a branded title block,
/// summary cards, titled sections and tables with proper column alignment.
///
/// The PDF and Excel libraries are large, so the drawing code lives in
/// report_render.dart and is downloaded only when someone exports.

enum ColumnAlign { left, center, right }

/// How a value is stored and formatted in Excel.
enum CellKind { text, integer, decimal, percent, money, hours }

class ReportColumn {
  const ReportColumn(
    this.title, {
    this.align = ColumnAlign.left,
    this.flex = 1,
    this.kind = CellKind.text,
  });

  /// A right-aligned numeric column.
  const ReportColumn.number(this.title, {this.flex = 1, this.kind = CellKind.integer})
    : align = ColumnAlign.right;

  final String title;
  final ColumnAlign align;
  final double flex;
  final CellKind kind;
}

class ReportKpi {
  const ReportKpi(this.label, this.value, {this.hint});

  final String label;
  final String value;
  final String? hint;
}

/// One table of the report. PDF cells use [rows]; Excel cells use [values]
/// (raw numbers) when given, so spreadsheets can sum and sort them.
class ReportTable {
  const ReportTable({
    required this.title,
    required this.columns,
    required this.rows,
    this.values,
    this.description,
    this.totals,
    this.totalValues,
    this.sheetName,
    this.empty = 'No records in this period.',
  });

  final String title;
  final String? description;
  final List<ReportColumn> columns;
  final List<List<String>> rows;
  final List<List<Object?>>? values;
  final List<String>? totals;
  final List<Object?>? totalValues;
  final String? sheetName;
  final String empty;
}

class ReportDocument {
  const ReportDocument({
    required this.title,
    required this.subtitle,
    required this.generatedAt,
    this.period,
    this.kpis = const [],
    this.tables = const [],
    this.notes = const [],
  });

  final String title;

  /// Usually the facility name.
  final String subtitle;
  final String? period;
  final DateTime generatedAt;
  final List<ReportKpi> kpis;
  final List<ReportTable> tables;
  final List<String> notes;

  String get generatedLabel =>
      '${DateTimeUtils.formatDate(generatedAt)}, ${DateTimeUtils.formatTime(generatedAt)}';

  /// Builds the PDF. Downloads the export code on first use.
  Future<Uint8List> toPdf() async {
    await render.loadLibrary();
    return render.ReportRenderer(this).toPdf();
  }

  /// Opens the PDF in the browser's share or print flow.
  Future<void> sharePdf(String filename) async {
    await render.loadLibrary();
    await render.sharePdf(await render.ReportRenderer(this).toPdf(), filename);
  }

  /// Writes the workbook. On the web this downloads the file and returns the bytes.
  Future<List<int>?> toExcel(String fileName) async {
    await render.loadLibrary();
    return render.ReportRenderer(this).toExcel(fileName);
  }
}
