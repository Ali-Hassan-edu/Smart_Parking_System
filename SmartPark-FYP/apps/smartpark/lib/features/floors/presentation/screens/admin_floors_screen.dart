import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/staff_operations.dart';
import 'package:smartpark/core/supabase/staff_queries.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminFloorsScreen extends StatefulWidget {
  const AdminFloorsScreen({super.key});

  @override
  State<AdminFloorsScreen> createState() => _AdminFloorsScreenState();
}

class _AdminFloorsScreenState extends State<AdminFloorsScreen> {
  final _name = TextEditingController();
  final _level = TextEditingController(text: '0');
  final _editorKey = GlobalKey();
  String? _facilityId;
  String? _editingId;
  String? _message;
  var _saving = false;
  late Future<List<List<Map<String, dynamic>>>> _future;

  @override
  void initState() {
    super.initState();
    _reload();
  }

  void _reload() {
    _future = Future.wait([
      staffRows('facilities', columns: 'id, name', orderBy: 'name'),
      staffRows(
        'parking_floors',
        columns: 'id, facility_id, name, level_index',
        orderBy: 'level_index',
      ),
    ]);
  }

  Future<void> _save() async {
    final level = int.tryParse(_level.text.trim());
    if (_facilityId == null || _name.text.trim().isEmpty || level == null) {
      setState(() => _message = 'Choose a facility, name, and level.');
      return;
    }
    setState(() {
      _saving = true;
      _message = null;
    });
    try {
      await const StaffOperations().saveFloor(
        id: _editingId,
        facilityId: _facilityId!,
        name: _name.text.trim(),
        levelIndex: level,
      );
      if (!mounted) return;
      _name.clear();
      _editingId = null;
      setState(() {
        _message = 'Floor saved.';
        _reload();
      });
    } on ApiException catch (error) {
      if (mounted) setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _saving = false);
      }
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _level.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AdminFacilityWorkspace(
      title: 'Floors',
      eyebrow: 'Parking infrastructure / Structure',
      description:
          'Organize facilities by level. Select an existing floor to edit its name or position.',
      icon: Icons.layers_rounded,
      body: FutureBuilder<List<List<Map<String, dynamic>>>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState != ConnectionState.done) {
            return const AdminFacilityLoading('Loading floors…');
          }
          if (snapshot.hasError) {
            return AdminFacilityNotice(
              message: '${snapshot.error}',
              tone: FacilityTone.error,
              icon: Icons.error_outline,
            );
          }
          final facilities = snapshot.data![0];
          final floors = snapshot.data![1];
          return AdminFacilityGrid(
            minWidth: 340,
            children: [
              AdminFacilityPanel(
                key: _editorKey,
                title: _editingId == null ? 'Add floor' : 'Edit floor',
                icon: _editingId == null
                    ? Icons.add_rounded
                    : Icons.edit_outlined,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AdminFacilityChoice(
                      label: 'Facility',
                      value: _facilityId,
                      options: {
                        for (final item in facilities)
                          '${item['id']}': facilityText(item['name']),
                      },
                      onChanged: (value) => setState(() => _facilityId = value),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _name,
                      decoration: const InputDecoration(
                        labelText: 'Floor name',
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: _level,
                      decoration: const InputDecoration(
                        labelText: 'Level index',
                        helperText: 'Use 0 for ground level.',
                      ),
                      keyboardType: const TextInputType.numberWithOptions(
                        signed: true,
                      ),
                    ),
                    const SizedBox(height: 14),
                    AdminFacilityNotice(
                      message: _message,
                      tone: switch (_message) {
                        'Floor saved.' => FacilityTone.positive,
                        _ when _message?.startsWith('Editing ') ?? false =>
                          FacilityTone.neutral,
                        _ => FacilityTone.error,
                      },
                    ),
                    AdminFacilitySubmit(
                      label: 'Save floor',
                      onPressed: _save,
                      saving: _saving,
                    ),
                  ],
                ),
              ),
              AdminFacilityPanel(
                title: 'Floor directory',
                icon: Icons.layers_outlined,
                description:
                    '${floors.length} ${floors.length == 1 ? 'floor' : 'floors'}',
                child: Column(
                  children: [
                    if (floors.isEmpty)
                      const AdminFacilityNotice(
                        message: 'No floors are available.',
                      ),
                    for (final floor in floors)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: AdminFacilityEntry(
                          title: facilityText(floor['name'], 'Unnamed floor'),
                          subtitle:
                              '${facilityNameOf(facilities, floor['facility_id'], 'Facility not listed')} · Level ${facilityText(floor['level_index'], 'not set')}',
                          icon: Icons.layers_outlined,
                          selected: _editingId == '${floor['id']}',
                          edit: true,
                          onTap: () {
                            setState(() {
                              _editingId = '${floor['id']}';
                              _facilityId = '${floor['facility_id']}';
                              _name.text = '${floor['name']}';
                              _level.text = '${floor['level_index']}';
                              _message = 'Editing ${floor['name']}';
                            });
                            final editor = _editorKey.currentContext;
                            if (editor != null) {
                              Scrollable.ensureVisible(
                                editor,
                                duration: facilityMotion(context),
                                curve: Curves.easeOut,
                                alignmentPolicy: ScrollPositionAlignmentPolicy
                                    .keepVisibleAtStart,
                              );
                            }
                          },
                        ),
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
