import 'package:flutter/material.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';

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
          return ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              if (widget.subtitle != null) Text(widget.subtitle!),
              const SizedBox(height: AppSpacing.sm),
              Text('${rows.length} records'),
              const SizedBox(height: AppSpacing.sm),
              if (rows.isEmpty)
                const Text('No records are visible for this account.')
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    columns: [
                      for (final column in widget.columns)
                        DataColumn(label: Text(column)),
                    ],
                    rows: [
                      for (final row in rows)
                        DataRow(
                          onSelectChanged: widget.onOpen == null
                              ? null
                              : (_) => widget.onOpen!(row),
                          cells: [
                            for (final column in widget.columns)
                              DataCell(Text('${row[column] ?? ''}')),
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
