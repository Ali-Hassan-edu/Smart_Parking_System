import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminFacilitiesScreen extends StatefulWidget {
  const AdminFacilitiesScreen({super.key});

  @override
  State<AdminFacilitiesScreen> createState() => _AdminFacilitiesScreenState();
}

class _AdminFacilitiesScreenState extends State<AdminFacilitiesScreen> {
  late Future<List<Map<String, dynamic>>> _facilities;

  @override
  void initState() {
    super.initState();
    _facilities = _load();
  }

  Future<List<Map<String, dynamic>>> _load() => staffRows(
    'facilities',
    columns: 'id, name, address, opens_at, closes_at, status',
    orderBy: 'name',
  );

  @override
  Widget build(BuildContext context) {
    return AdminFacilityWorkspace(
      title: 'Facilities',
      eyebrow: 'Parking infrastructure',
      description:
          'Manage each facility’s operating hours and reservation availability.',
      icon: Icons.apartment_rounded,
      actions: [
        FilledButton.icon(
          onPressed: () => context.go(RoutePaths.adminAddFacility),
          icon: const Icon(Icons.add_rounded),
          label: const Text('Add facility'),
        ),
        OutlinedButton.icon(
          onPressed: () {
            final facilities = _load();
            setState(() {
              _facilities = facilities;
            });
          },
          icon: const Icon(Icons.refresh_rounded),
          label: const Text('Refresh'),
        ),
      ],
      body: FutureBuilder<List<Map<String, dynamic>>>(
        future: _facilities,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminFacilityLoading('Loading facilities…');
          }
          if (snapshot.hasError) {
            return AdminFacilityNotice(
              message: '${snapshot.error}',
              tone: FacilityTone.error,
              icon: Icons.error_outline,
            );
          }
          final rows = snapshot.data ?? [];
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminFacilityTag(
                '${rows.length} ${rows.length == 1 ? 'facility' : 'facilities'}',
                icon: Icons.apartment_outlined,
              ),
              const SizedBox(height: 12),
              if (rows.isEmpty)
                const AdminFacilityNotice(
                  message: 'No facilities are visible for this account.',
                )
              else
                AdminFacilityGrid(
                  minWidth: 310,
                  maxColumns: 3,
                  children: [
                    for (final row in rows)
                      _FacilityCard(key: ValueKey(row['id']), row: row),
                  ],
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FacilityCard extends StatelessWidget {
  const _FacilityCard({required this.row, super.key});

  final Map<String, dynamic> row;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final opens = facilityTimeInput(row['opens_at']);
    final closes = facilityTimeInput(row['closes_at']);
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.go(
          RoutePaths.adminFacilityDetails.replaceFirst(
            ':facilityId',
            '${row['id']}',
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AdminFacilityTag(
                facilityWords(row['status']),
                tone: switch (row['status']) {
                  'active' => FacilityTone.positive,
                  'disabled' => FacilityTone.attention,
                  _ => FacilityTone.neutral,
                },
                icon: Icons.circle_notifications_outlined,
              ),
              const SizedBox(height: 12),
              Text(
                facilityText(row['name'], 'Unnamed facility'),
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                facilityText(row['address'], 'No address listed'),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const Divider(height: 24),
              Row(
                children: [
                  Icon(
                    Icons.schedule_rounded,
                    color: colors.secondary,
                    size: 18,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      opens.isEmpty || closes.isEmpty
                          ? 'Hours not listed'
                          : '$opens–$closes local time',
                      style: theme.textTheme.labelLarge,
                    ),
                  ),
                  Icon(Icons.chevron_right_rounded, color: colors.secondary),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
