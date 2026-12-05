import 'dart:math' as math;
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:smartpark/core/utils/date_time_utils.dart';

/// Shared look for every SmartPark PDF and Excel export: a branded title block,
/// summary cards, titled sections and tables with proper column alignment.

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

  // ── PDF ───────────────────────────────────────────────────────────────────

  static const _navy = PdfColor.fromInt(0xFF021625);
  static const _teal = PdfColor.fromInt(0xFF147D78);
  static const _mint = PdfColor.fromInt(0xFF9EEBD7);
  static const _tint = PdfColor.fromInt(0xFFE8F5F2);
  static const _zebra = PdfColor.fromInt(0xFFF6F9F9);
  static const _line = PdfColor.fromInt(0xFFD5DDE3);
  static const _ink = PdfColor.fromInt(0xFF0B1C30);
  static const _muted = PdfColor.fromInt(0xFF5B6670);

  /// The built-in PDF fonts only cover Latin-1, so typographic dashes become hyphens.
  static String _p(String text) => text.replaceAll('–', '-').replaceAll('—', '-').replaceAll('•', '-');

  Future<Uint8List> toPdf() async {
    final document = pw.Document(title: '$title – $subtitle', author: 'SmartPark');
    document.addPage(
      pw.MultiPage(
        pageTheme: pw.PageTheme(
          pageFormat: PdfPageFormat.a4,
          margin: const pw.EdgeInsets.fromLTRB(36, 32, 36, 36),
          theme: pw.ThemeData.withFont(
            base: pw.Font.helvetica(),
            bold: pw.Font.helveticaBold(),
            italic: pw.Font.helveticaOblique(),
          ),
        ),
        header: (context) => context.pageNumber == 1
            ? pw.SizedBox()
            : pw.Container(
                margin: const pw.EdgeInsets.only(bottom: 14),
                padding: const pw.EdgeInsets.only(bottom: 6),
                decoration: const pw.BoxDecoration(
                  border: pw.Border(bottom: pw.BorderSide(color: _line)),
                ),
                child: pw.Row(
                  children: [
                    _brandMark(12),
                    pw.SizedBox(width: 6),
                    pw.Text(
                      _p('SmartPark  |  $title'),
                      style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 9, color: _ink),
                    ),
                    pw.Spacer(),
                    pw.Text(_p(subtitle), style: const pw.TextStyle(fontSize: 9, color: _muted)),
                  ],
                ),
              ),
        footer: (context) => pw.Container(
          margin: const pw.EdgeInsets.only(top: 12),
          padding: const pw.EdgeInsets.only(top: 6),
          decoration: const pw.BoxDecoration(
            border: pw.Border(top: pw.BorderSide(color: _line)),
          ),
          child: pw.Row(
            children: [
              pw.Text(
                'Generated $generatedLabel  ·  SmartPark Smart Parking Management System',
                style: const pw.TextStyle(fontSize: 7.5, color: _muted),
              ),
              pw.Spacer(),
              pw.Text(
                'Page ${context.pageNumber} of ${context.pagesCount}',
                style: pw.TextStyle(fontSize: 7.5, color: _ink, fontWeight: pw.FontWeight.bold),
              ),
            ],
          ),
        ),
        build: (context) => [
          _cover(),
          if (kpis.isNotEmpty) ...[pw.SizedBox(height: 16), _kpiGrid()],
          for (final table in tables) ..._section(table),
          if (notes.isNotEmpty) ...[
            pw.SizedBox(height: 18),
            pw.Container(
              padding: const pw.EdgeInsets.all(10),
              decoration: pw.BoxDecoration(
                color: _zebra,
                border: pw.Border.all(color: _line),
                borderRadius: const pw.BorderRadius.all(pw.Radius.circular(6)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    'NOTES',
                    style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold, color: _teal, letterSpacing: 1),
                  ),
                  pw.SizedBox(height: 4),
                  for (final note in notes)
                    pw.Padding(
                      padding: const pw.EdgeInsets.only(top: 3),
                      child: pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Container(
                            width: 3.5,
                            height: 3.5,
                            margin: const pw.EdgeInsets.only(top: 3, right: 6),
                            decoration: const pw.BoxDecoration(color: _teal, shape: pw.BoxShape.circle),
                          ),
                          pw.Expanded(child: pw.Text(_p(note), style: const pw.TextStyle(fontSize: 8, color: _muted))),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
    return document.save();
  }

  static pw.Widget _brandMark(double size) => pw.Container(
    width: size,
    height: size,
    alignment: pw.Alignment.center,
    decoration: pw.BoxDecoration(
      color: _mint,
      borderRadius: pw.BorderRadius.all(pw.Radius.circular(size * 0.28)),
    ),
    child: pw.Text(
      'P',
      style: pw.TextStyle(fontSize: size * 0.68, fontWeight: pw.FontWeight.bold, color: _navy),
    ),
  );

  pw.Widget _cover() {
    return pw.Container(
      padding: const pw.EdgeInsets.fromLTRB(20, 18, 20, 18),
      decoration: const pw.BoxDecoration(
        gradient: pw.LinearGradient(colors: [_navy, PdfColor.fromInt(0xFF0E4A55)]),
        borderRadius: pw.BorderRadius.all(pw.Radius.circular(10)),
      ),
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          _brandMark(34),
          pw.SizedBox(width: 14),
          pw.Expanded(
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(
                  'SMARTPARK REPORT',
                  style: pw.TextStyle(color: _mint, fontSize: 8, fontWeight: pw.FontWeight.bold, letterSpacing: 1.6),
                ),
                pw.SizedBox(height: 3),
                pw.Text(
                  _p(title),
                  style: pw.TextStyle(color: PdfColors.white, fontSize: 21, fontWeight: pw.FontWeight.bold),
                ),
                pw.SizedBox(height: 4),
                pw.Text(_p(subtitle), style: const pw.TextStyle(color: PdfColors.white, fontSize: 11)),
              ],
            ),
          ),
          pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.end,
            children: [
              if (period != null) ...[
                _coverLabel('PERIOD'),
                pw.Text(_p(period!), style: const pw.TextStyle(color: PdfColors.white, fontSize: 9)),
                pw.SizedBox(height: 6),
              ],
              _coverLabel('GENERATED'),
              pw.Text(generatedLabel, style: const pw.TextStyle(color: PdfColors.white, fontSize: 9)),
            ],
          ),
        ],
      ),
    );
  }

  static pw.Widget _coverLabel(String text) => pw.Text(
    text,
    style: pw.TextStyle(color: _mint, fontSize: 7, fontWeight: pw.FontWeight.bold, letterSpacing: 1.2),
  );

  pw.Widget _kpiGrid() {
    const perRow = 4;
    final rows = <List<ReportKpi>>[
      for (var i = 0; i < kpis.length; i += perRow) kpis.sublist(i, math.min(i + perRow, kpis.length)),
    ];
    return pw.Column(
      children: [
        for (final row in rows)
          pw.Padding(
            padding: const pw.EdgeInsets.only(bottom: 8),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < perRow; i++) ...[
                  if (i > 0) pw.SizedBox(width: 8),
                  pw.Expanded(child: i < row.length ? _kpi(row[i]) : pw.SizedBox()),
                ],
              ],
            ),
          ),
      ],
    );
  }

  static pw.Widget _kpi(ReportKpi kpi) => pw.ClipRRect(
    horizontalRadius: 6,
    verticalRadius: 6,
    child: pw.Container(
      height: 58,
      color: _tint,
      child: pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.stretch,
        children: [
          pw.Container(width: 3, color: _teal),
          pw.Expanded(child: _kpiBody(kpi)),
        ],
      ),
    ),
  );

  static pw.Widget _kpiBody(ReportKpi kpi) => pw.Padding(
    padding: const pw.EdgeInsets.fromLTRB(9, 8, 9, 8),
    child: pw.Column(
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
      children: [
        pw.Text(
          _p(kpi.label.toUpperCase()),
          maxLines: 1,
          style: pw.TextStyle(fontSize: 6.8, color: _muted, fontWeight: pw.FontWeight.bold, letterSpacing: 0.6),
        ),
        pw.Text(
          _p(kpi.value),
          maxLines: 1,
          style: pw.TextStyle(fontSize: 15, color: _ink, fontWeight: pw.FontWeight.bold),
        ),
        pw.Text(_p(kpi.hint ?? ' '), maxLines: 1, style: const pw.TextStyle(fontSize: 6.8, color: _muted)),
      ],
    ),
  );

  List<pw.Widget> _section(ReportTable table) {
    return [
      pw.SizedBox(height: 18),
      pw.Row(
        crossAxisAlignment: pw.CrossAxisAlignment.center,
        children: [
          pw.Container(width: 4, height: 14, color: _teal),
          pw.SizedBox(width: 8),
          pw.Text(
            _p(table.title),
            style: pw.TextStyle(fontSize: 12.5, fontWeight: pw.FontWeight.bold, color: _ink),
          ),
          pw.Spacer(),
          pw.Text(
            '${table.rows.length} ${table.rows.length == 1 ? 'row' : 'rows'}',
            style: const pw.TextStyle(fontSize: 8, color: _muted),
          ),
        ],
      ),
      if (table.description != null)
        pw.Padding(
          padding: const pw.EdgeInsets.only(left: 12, top: 3),
          child: pw.Text(_p(table.description!), style: const pw.TextStyle(fontSize: 8.5, color: _muted)),
        ),
      pw.SizedBox(height: 8),
      if (table.rows.isEmpty)
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(12),
          decoration: pw.BoxDecoration(border: pw.Border.all(color: _line)),
          child: pw.Text(_p(table.empty), style: const pw.TextStyle(fontSize: 9, color: _muted)),
        )
      else
        _table(table),
    ];
  }

  static pw.Alignment _alignment(ColumnAlign align) => switch (align) {
    ColumnAlign.left => pw.Alignment.centerLeft,
    ColumnAlign.center => pw.Alignment.center,
    ColumnAlign.right => pw.Alignment.centerRight,
  };

  static pw.TextAlign _textAlign(ColumnAlign align) => switch (align) {
    ColumnAlign.left => pw.TextAlign.left,
    ColumnAlign.center => pw.TextAlign.center,
    ColumnAlign.right => pw.TextAlign.right,
  };

  pw.Widget _table(ReportTable table) {
    final columns = table.columns;
    pw.Widget cell(String text, int index, {bool header = false, bool total = false}) => pw.Container(
      alignment: _alignment(columns[index].align),
      padding: const pw.EdgeInsets.symmetric(horizontal: 5, vertical: 5.5),
      child: pw.Text(
        _p(text),
        textAlign: _textAlign(columns[index].align),
        style: pw.TextStyle(
          fontSize: header ? 8 : 8.6,
          color: header ? PdfColors.white : _ink,
          fontWeight: header || total || index == 0 ? pw.FontWeight.bold : pw.FontWeight.normal,
          letterSpacing: 0,
        ),
      ),
    );
    return pw.Table(
      columnWidths: {for (var i = 0; i < columns.length; i++) i: pw.FlexColumnWidth(columns[i].flex)},
      defaultVerticalAlignment: pw.TableCellVerticalAlignment.middle,
      border: const pw.TableBorder(
        bottom: pw.BorderSide(color: _line),
        horizontalInside: pw.BorderSide(color: _line, width: 0.5),
      ),
      children: [
        pw.TableRow(
          repeat: true,
          decoration: const pw.BoxDecoration(color: _navy),
          children: [for (var i = 0; i < columns.length; i++) cell(columns[i].title, i, header: true)],
        ),
        for (var r = 0; r < table.rows.length; r++)
          pw.TableRow(
            decoration: pw.BoxDecoration(color: r.isOdd ? _zebra : PdfColors.white),
            children: [for (var i = 0; i < columns.length; i++) cell(i < table.rows[r].length ? table.rows[r][i] : '', i)],
          ),
        if (table.totals != null)
          pw.TableRow(
            decoration: const pw.BoxDecoration(
              color: _tint,
              border: pw.Border(top: pw.BorderSide(color: _teal, width: 1.2)),
            ),
            children: [for (var i = 0; i < columns.length; i++) cell(i < table.totals!.length ? table.totals![i] : '', i, total: true)],
          ),
      ],
    );
  }

  // ── Excel ─────────────────────────────────────────────────────────────────

  static final _xNavy = ExcelColor.fromHexString('#021625');
  static final _xTeal = ExcelColor.fromHexString('#147D78');
  static final _xTint = ExcelColor.fromHexString('#E8F5F2');
  static final _xZebra = ExcelColor.fromHexString('#F6F9F9');
  static final _xLine = ExcelColor.fromHexString('#D5DDE3');
  static final _xInk = ExcelColor.fromHexString('#0B1C30');
  static final _xMuted = ExcelColor.fromHexString('#5B6670');

  static NumFormat _format(CellKind kind) => switch (kind) {
    CellKind.text => NumFormat.standard_0,
    CellKind.integer => NumFormat.standard_3,
    CellKind.decimal => NumFormat.standard_4,
    CellKind.percent => const CustomNumericNumFormat(formatCode: '0.0%'),
    CellKind.money => const CustomNumericNumFormat(formatCode: '"PKR "#,##0.00'),
    CellKind.hours => const CustomNumericNumFormat(formatCode: '#,##0.0" h"'),
  };

  static HorizontalAlign _xAlign(ColumnAlign align) => switch (align) {
    ColumnAlign.left => HorizontalAlign.Left,
    ColumnAlign.center => HorizontalAlign.Center,
    ColumnAlign.right => HorizontalAlign.Right,
  };

  static Border _border([ExcelColor? color]) => Border(borderStyle: BorderStyle.Thin, borderColorHex: color ?? _xLine);

  static CellValue? _value(Object? value) => switch (value) {
    null => null,
    final int v => IntCellValue(v),
    final double v => DoubleCellValue(v),
    final CellValue v => v,
    _ => TextCellValue('$value'),
  };

  /// Writes the workbook: a Summary sheet with the cards, then one sheet per table.
  /// On the web this downloads the file and returns the bytes.
  List<int>? toExcel(String fileName) {
    final workbook = Excel.createExcel();
    final defaultSheet = workbook.getDefaultSheet();

    // Summary sheet.
    final summaryColumns = [
      const ReportColumn('Measure', flex: 2),
      const ReportColumn('Value', align: ColumnAlign.right),
      const ReportColumn('Details'),
    ];
    _sheet(
      workbook,
      'Summary',
      ReportTable(
        title: 'Summary',
        columns: summaryColumns,
        rows: [
          for (final kpi in kpis) [kpi.label, kpi.value, kpi.hint ?? ''],
        ],
      ),
    );
    final usedNames = <String>{'Summary'};
    for (final table in tables) {
      var name = (table.sheetName ?? table.title).replaceAll(RegExp(r'[\\/?*\[\]:]'), ' ').trim();
      if (name.length > 31) name = name.substring(0, 31).trim();
      var unique = name;
      var n = 2;
      while (usedNames.contains(unique)) {
        unique = '${name.substring(0, math.min(name.length, 28))} $n';
        n++;
      }
      usedNames.add(unique);
      _sheet(workbook, unique, table);
    }
    if (defaultSheet != null && !usedNames.contains(defaultSheet)) {
      workbook.delete(defaultSheet);
    }
    workbook.setDefaultSheet('Summary');
    return workbook.save(fileName: fileName);
  }

  void _sheet(Excel workbook, String name, ReportTable table) {
    final sheet = workbook[name];
    final columns = table.columns;
    final last = columns.length - 1;
    CellIndex at(int column, int row) => CellIndex.indexByColumnRow(columnIndex: column, rowIndex: row);

    // Width (in Excel character units) the banner text needs, so it is never cut off.
    var bannerWidth = 0.0;
    void banner(int row, String text, CellStyle style, double height, {double scale = 1}) {
      // Merge first: the excel package resets a merged cell's style, so style afterwards.
      if (last > 0) sheet.merge(at(0, row), at(last, row));
      sheet.cell(at(0, row))
        ..value = TextCellValue(text)
        ..cellStyle = style;
      for (var c = 1; c <= last; c++) {
        sheet.cell(at(c, row)).cellStyle = style;
      }
      sheet.setRowHeight(row, height);
      bannerWidth = math.max(bannerWidth, text.length * scale + 2);
    }

    banner(
      0,
      'SmartPark  |  $title${table.title == title ? '' : ' — ${table.title}'}',
      CellStyle(
        bold: true,
        fontSize: 15,
        fontColorHex: ExcelColor.white,
        backgroundColorHex: _xNavy,
        verticalAlign: VerticalAlign.Center,
      ),
      30,
      scale: 1.45,
    );
    banner(
      1,
      [subtitle, ?period].join('   ·   '),
      CellStyle(
        bold: true,
        fontSize: 11,
        fontColorHex: _xInk,
        backgroundColorHex: _xTint,
        verticalAlign: VerticalAlign.Center,
      ),
      21,
      scale: 1.1,
    );
    banner(
      2,
      'Generated $generatedLabel${table.description == null ? '' : '   ·   ${table.description}'}',
      CellStyle(italic: true, fontSize: 9, fontColorHex: _xMuted, verticalAlign: VerticalAlign.Center),
      18,
      scale: 0.85,
    );

    const headerRow = 4;
    for (var c = 0; c <= last; c++) {
      sheet.cell(at(c, headerRow))
        ..value = TextCellValue(columns[c].title)
        ..cellStyle = CellStyle(
          bold: true,
          fontColorHex: ExcelColor.white,
          backgroundColorHex: _xTeal,
          horizontalAlign: _xAlign(columns[c].align),
          verticalAlign: VerticalAlign.Center,
          textWrapping: TextWrapping.WrapText,
          leftBorder: _border(_xTeal),
          rightBorder: _border(_xTeal),
          topBorder: _border(_xTeal),
          bottomBorder: _border(_xTeal),
        );
    }
    sheet.setRowHeight(headerRow, 24);

    final values = table.values ?? table.rows;
    final widths = [for (final column in columns) column.title.length + 4.0];
    var row = headerRow + 1;
    if (values.isEmpty) {
      banner(row, table.empty, CellStyle(italic: true, fontColorHex: _xMuted), 20);
      row++;
    }
    for (var r = 0; r < values.length; r++, row++) {
      final fill = r.isOdd ? _xZebra : ExcelColor.white;
      for (var c = 0; c <= last; c++) {
        final raw = c < values[r].length ? values[r][c] : null;
        final numeric = raw is num;
        sheet.cell(at(c, row))
          ..value = _value(raw)
          ..cellStyle = CellStyle(
            bold: c == 0,
            fontColorHex: _xInk,
            backgroundColorHex: fill,
            horizontalAlign: _xAlign(columns[c].align),
            verticalAlign: VerticalAlign.Center,
            numberFormat: numeric ? _format(columns[c].kind) : NumFormat.standard_0,
            leftBorder: _border(),
            rightBorder: _border(),
            topBorder: _border(),
            bottomBorder: _border(),
          );
        final shown = c < table.rows.length && r < table.rows.length && c < table.rows[r].length
            ? table.rows[r][c]
            : '${raw ?? ''}';
        widths[c] = math.max(widths[c], shown.length + 4.0);
      }
      sheet.setRowHeight(row, 19);
    }
    final totals = table.totalValues ?? table.totals;
    if (totals != null) {
      for (var c = 0; c <= last; c++) {
        final raw = c < totals.length ? totals[c] : null;
        sheet.cell(at(c, row))
          ..value = _value(raw)
          ..cellStyle = CellStyle(
            bold: true,
            fontColorHex: _xInk,
            backgroundColorHex: _xTint,
            horizontalAlign: _xAlign(columns[c].align),
            verticalAlign: VerticalAlign.Center,
            numberFormat: raw is num ? _format(columns[c].kind) : NumFormat.standard_0,
            topBorder: Border(borderStyle: BorderStyle.Medium, borderColorHex: _xTeal),
            bottomBorder: Border(borderStyle: BorderStyle.Medium, borderColorHex: _xTeal),
            leftBorder: _border(),
            rightBorder: _border(),
          );
      }
      sheet.setRowHeight(row, 21);
    }
    final fitted = [for (final width in widths) width.clamp(10.0, 46.0)];
    final total = fitted.fold<double>(0, (sum, width) => sum + width);
    // Narrow sheets get the spare width on the last column so the banner text fits.
    if (total < bannerWidth) fitted[last] += bannerWidth - total;
    for (var c = 0; c <= last; c++) {
      sheet.setColumnWidth(c, fitted[c]);
    }
  }
}
