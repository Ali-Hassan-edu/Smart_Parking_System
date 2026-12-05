import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';

class StaffRecordsPage extends StatefulWidget {
  const StaffRecordsPage({
    required this.title,
    required this.columns,
    required this.load,
    this.subtitle,
    this.createLabel,
    this.onCreate,
    this.onOpen,
    this.adminSection,
    this.adminIcon,
    super.key,
  });

  final String title;
  final String? subtitle;
  final List<String> columns;
  final Future<List<Map<String, dynamic>>> Function() load;
  final String? createLabel;
  final VoidCallback? onCreate;
  final void Function(Map<String, dynamic> row)? onOpen;
  final String? adminSection;
  final IconData? adminIcon;

  @override
  State<StaffRecordsPage> createState() => _StaffRecordsPageState();
}

class _StaffRecordsPageState extends State<StaffRecordsPage> {
  late Future<List<Map<String, dynamic>>> _future;
  final _horizontal = ScrollController();

  @override
  void initState() {
    super.initState();
    _future = widget.load();
  }

  void _refresh() {
    final next = widget.load();
    setState(() {
      _future = next;
    });
  }

  @override
  void dispose() {
    _horizontal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final section = widget.adminSection;
    if (section != null) return _buildAdmin(section);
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
            onPressed: _refresh,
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
                Text(
                  widget.subtitle!,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    height: 1.35,
                  ),
                ),
              const SizedBox(height: AppSpacing.sm),
              Text(
                rows.isEmpty
                    ? 'No records'
                    : '${rows.length} ${rows.length == 1 ? 'record' : 'records'}',
                style: const TextStyle(
                  fontWeight: FontWeight.w700,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: AppSpacing.sm),
              if (rows.isEmpty)
                const Text(
                  'Nothing is visible for this account yet.',
                  style: TextStyle(color: AppColors.secondaryText),
                )
              else if (!wide)
                for (final row in rows)
                  _RecordCard(
                    columns: widget.columns,
                    row: row,
                    onOpen: widget.onOpen,
                  )
              else
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: DataTable(
                    showCheckboxColumn: false,
                    columns: [
                      for (final column in widget.columns)
                        DataColumn(label: Text(DateTimeUtils.words(column))),
                    ],
                    rows: [
                      for (final row in rows)
                        DataRow(
                          onSelectChanged: widget.onOpen == null
                              ? null
                              : (_) => widget.onOpen!(row),
                          cells: [
                            for (final column in widget.columns)
                              DataCell(
                                Text(DateTimeUtils.presentValue(row[column])),
                              ),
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

  Widget _buildAdmin(String section) {
    return AdminRecordsWorkspace(
      section: section,
      title: widget.title,
      icon: widget.adminIcon ?? Icons.list_alt_outlined,
      description: widget.subtitle,
      actions: [
        if (widget.onCreate != null)
          FilledButton.icon(
            onPressed: widget.onCreate,
            icon: const Icon(Icons.add),
            label: Text(widget.createLabel ?? 'Create'),
          ),
        OutlinedButton.icon(
          onPressed: _refresh,
          icon: const Icon(Icons.refresh),
          label: const Text('Refresh'),
        ),
      ],
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminRecordState.loading();
          }
          if (snapshot.hasError) {
            return AdminRecordState.error(message: '${snapshot.error}');
          }
          final rows = snapshot.data ?? [];
          if (rows.isEmpty) {
            return const AdminRecordState.empty(
              title: 'No records yet',
              message: 'No records are visible to this account.',
            );
          }
          return LayoutBuilder(
            builder: (context, constraints) {
              final wide =
                  constraints.maxWidth >= 720 &&
                  MediaQuery.textScalerOf(context).scale(14) <= 19;
              return AdminRecordSections(
                children: [
                  Text(
                    '${rows.length} ${rows.length == 1 ? 'record' : 'records'}',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  if (wide)
                    _adminTable(context, rows, constraints.maxWidth)
                  else
                    for (final row in rows) _adminCard(row),
                ],
              );
            },
          );
        },
      ),
    );
  }

  Widget _adminTable(
    BuildContext context,
    List<Map<String, dynamic>> rows,
    double width,
  ) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return AdminRecordPanel(
      padding: const EdgeInsets.only(bottom: AppSpacing.xs),
      child: Scrollbar(
        controller: _horizontal,
        child: SingleChildScrollView(
          controller: _horizontal,
          scrollDirection: Axis.horizontal,
          child: ConstrainedBox(
            constraints: BoxConstraints(minWidth: width),
            child: DataTable(
              showCheckboxColumn: false,
              headingRowColor: WidgetStatePropertyAll(
                colors.surfaceContainerLow,
              ),
              headingTextStyle: theme.textTheme.labelLarge?.copyWith(
                color: colors.onSurfaceVariant,
                fontWeight: FontWeight.w700,
              ),
              dataRowColor: WidgetStateProperty.resolveWith(
                (states) =>
                    states.contains(WidgetState.hovered) ||
                        states.contains(WidgetState.focused)
                    ? colors.primary.withValues(alpha: .08)
                    : null,
              ),
              dataRowMinHeight: 52,
              dataRowMaxHeight: double.infinity,
              columns: [
                for (final column in widget.columns)
                  DataColumn(label: Text(_adminColumnLabel(column))),
              ],
              rows: [
                for (final row in rows)
                  DataRow(
                    onSelectChanged: widget.onOpen == null
                        ? null
                        : (_) => widget.onOpen!(row),
                    cells: [
                      for (final column in widget.columns)
                        DataCell(
                          ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 250),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(vertical: 8),
                              child: _adminValueWidget(column, row[column]),
                            ),
                          ),
                        ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _adminCard(Map<String, dynamic> row) {
    final primary = widget.columns.first;
    return AdminRecordEntry(
      key: row['id'] == null ? null : ValueKey(row['id']),
      title: _isStatus(primary)
          ? _adminColumnLabel(primary)
          : _adminValue(primary, row[primary]),
      icon: widget.adminIcon,
      onTap: widget.onOpen == null ? null : () => widget.onOpen!(row),
      details: [
        if (_isStatus(primary)) AdminRecordStatus(row[primary]),
        for (final column in widget.columns.skip(1))
          if (_isStatus(column) && row[column] != null)
            AdminRecordStatus(row[column])
          else
            Text(
              '${_adminColumnLabel(column)}: ${_adminValue(column, row[column])}',
            ),
      ],
    );
  }

  static const _statuses = {
    'phase',
    'status',
    'outcome',
    'health_status',
    'confirmed_occupancy',
    'enabled',
  };

  static bool _isStatus(String column) => _statuses.contains(column);

  static String _adminColumnLabel(String column) => switch (column) {
    'created_at' => 'Recorded',
    'started_at' => 'Started',
    'parked_at' => 'Parked',
    'first_hour_minor' => 'First hour',
    'next_hour_minor' => 'Next hour',
    'quoted_amount_minor' => 'Quote',
    'amount_minor' => 'Amount',
    'peak_multiplier_bps' => 'Peak multiplier',
    'device_id' => 'Device',
    'booking_id' => 'Reservation ID',
    'last_heartbeat_at' => 'Last heartbeat',
    'health_status' => 'Health',
    _ => adminRecordLabel(column),
  };

  static Widget _adminValueWidget(String column, Object? value) =>
      _isStatus(column) && value != null
      ? AdminRecordStatus(value)
      : Text(_adminValue(column, value));

  static String _adminValue(String column, Object? value) {
    if (column.endsWith('_minor')) return adminRecordAmount(value);
    if (column.endsWith('_at')) return adminRecordDate(value);
    if (column == 'peak_multiplier_bps' && value is num) {
      return '${value / 10000}×';
    }
    if (column == 'device_id') return '${value ?? '—'}';
    if (column.endsWith('_id')) return DateTimeUtils.presentValue(value);
    return adminRecordLabel(value);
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
      (column) =>
          column != null &&
          column != 'id' &&
          '${row[column] ?? ''}'.trim().isNotEmpty,
      orElse: () => columns.isEmpty ? null : columns.first,
    );
    final title = titleColumn == null
        ? 'Record'
        : DateTimeUtils.presentValue(row[titleColumn]);
    final details = [
      for (final column in columns)
        if (column != titleColumn &&
            column != 'id' &&
            '${row[column] ?? ''}'.trim().isNotEmpty)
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
                Text(
                  title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.primary,
                  ),
                ),
                for (final line in details.take(4))
                  Padding(
                    padding: const EdgeInsets.only(top: 4),
                    child: Text(
                      line,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        height: 1.3,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
