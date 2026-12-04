import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class StaffRecordsPage extends StatefulWidget {
  const StaffRecordsPage({
    required this.title,
    required this.columns,
    required this.load,
    this.subtitle,
    this.createLabel,
    this.onCreate,
    this.onOpen,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<String> columns;
  final Future<List<Map<String, dynamic>>> Function() load;
  final String? createLabel;
  final VoidCallback? onCreate;
  final void Function(Map<String, dynamic> row)? onOpen;

  @override
  State<StaffRecordsPage> createState() => _StaffRecordsPageState();
}

class _StaffRecordsPageState extends State<StaffRecordsPage> {
  late Future<List<Map<String, dynamic>>> _future;

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(widget.title, overflow: TextOverflow.ellipsis),
        actions: [
          if (widget.onCreate != null)
            IconButton(
              tooltip: widget.createLabel ?? 'Create',
              onPressed: widget.onCreate,
              icon: const Icon(Icons.add),
            ),
          IconButton(
            tooltip: 'Refresh',
            onPressed: () => setState(() => _future = widget.load()),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text('${snapshot.error}'));
          }
          final rows = snapshot.data ?? [];
          final wide = MediaQuery.sizeOf(context).width >= 800;
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (widget.subtitle != null)
                Text(widget.subtitle!, style: const TextStyle(color: AppColors.secondaryText, height: 1.35)),
              const SizedBox(height: AppSpacing.sm),
              Text(
                rows.isEmpty ? 'No records' : '${rows.length} ${rows.length == 1 ? 'record' : 'records'}',
                style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (rows.isEmpty)
                const Text('Nothing is visible for this account yet.', style: TextStyle(color: AppColors.secondaryText))
              else if (!wide)
                for (final row in rows) _RecordCard(columns: widget.columns, row: row, onOpen: widget.onOpen)
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    columns: [
                      for (final column in widget.columns) DataColumn(label: Text(DateTimeUtils.words(column))),
                    ],
                    rows: [
                      for (final row in rows)
                        DataRow(
                          onSelectChanged: widget.onOpen == null ? null : (_) => widget.onOpen!(row),
                          cells: [
                            for (final column in widget.columns) DataCell(Text(DateTimeUtils.presentValue(row[column]))),
                          ],
                        ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _RecordCard extends StatelessWidget {
  const _RecordCard({required this.columns, required this.row, this.onOpen});

  final List<String> columns;
  final Map<String, dynamic> row;
  final void Function(Map<String, dynamic> row)? onOpen;

  @override
  Widget build(BuildContext context) {
    final titleColumn = columns.cast<String?>().firstWhere(
      (column) => column != null && column != 'id' && '${row[column] ?? ''}'.trim().isNotEmpty,
      orElse: () => columns.isEmpty ? null : columns.first,
    );
    final title = titleColumn == null ? 'Record' : DateTimeUtils.presentValue(row[titleColumn]);
    final details = [
      for (final column in columns)
        if (column != titleColumn && column != 'id' && '${row[column] ?? ''}'.trim().isNotEmpty)
          '${DateTimeUtils.words(column)}: ${DateTimeUtils.presentValue(row[column])}',
    ];
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Material(
        color: AppColors.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: const BorderSide(color: AppColors.border),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onOpen == null ? null : () => onOpen!(row),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w700, color: AppColors.primary)),
                for (final line in details.take(4))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(line, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(color: AppColors.secondaryText, height: 1.3)),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
