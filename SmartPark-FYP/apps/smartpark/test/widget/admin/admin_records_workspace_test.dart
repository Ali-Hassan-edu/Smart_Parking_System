import 'dart:async';
import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/features/billing/presentation/screens/admin_create_pricing_rule_screen.dart';
import 'package:smartpark/features/bookings/presentation/screens/admin_reservation_details_screen.dart';
import 'package:smartpark/shared/widgets/data/admin_records_workspace.dart';
import 'package:smartpark/shared/widgets/data/staff_records_page.dart';
import 'package:smartpark/shared/widgets/forms/staff_editor.dart';

void main() {
  const record = <String, dynamic>{
    'id': 'session-001',
    'phase': 'checked_in',
    'started_at': '2026-12-01T10:30:00Z',
    'quoted_amount_minor': 125050,
  };

  testWidgets('wide admin table retains create, open, and refresh actions', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(1100, 760));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    var loads = 0;
    var created = false;
    Map<String, dynamic>? opened;
    await tester.pumpWidget(
      _app(
        StaffRecordsPage(
          title: 'Parking sessions',
          adminSection: 'Parking operations',
          columns: const ['phase', 'started_at', 'quoted_amount_minor'],
          createLabel: 'Create record',
          onCreate: () => created = true,
          onOpen: (row) => opened = row,
          load: () async {
            loads++;
            return [record];
          },
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(DataTable), findsOneWidget);
    expect(find.text('Checked in'), findsOneWidget);
    expect(find.text('PKR 1,250.50'), findsOneWidget);
    expect(find.textContaining('2026-12-01T10:30:00Z'), findsNothing);
    await tester.tap(find.text('Checked in'));
    expect(opened, same(record));
    await tester.tap(find.text('Create record'));
    expect(created, isTrue);
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(loads, 2);
  });

  testWidgets('compact large-text records reflow into reduced-motion cards', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(360, 820));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    Map<String, dynamic>? opened;
    await tester.pumpWidget(
      _app(
        StaffRecordsPage(
          title: 'Parking sessions',
          adminSection: 'Parking operations',
          adminIcon: Icons.timelapse_outlined,
          columns: const ['phase', 'started_at', 'quoted_amount_minor'],
          load: () async => [record],
          onOpen: (row) => opened = row,
        ),
        textScale: 1.8,
        reduceMotion: true,
      ),
    );
    await tester.pumpAndSettle();

    final entry = find.byType(AdminRecordEntry);
    expect(find.byType(DataTable), findsNothing);
    expect(entry, findsOneWidget);
    expect(find.text('Quote: PKR 1,250.50'), findsOneWidget);
    final containers = find.descendant(
      of: entry,
      matching: find.byType(AnimatedContainer),
    );
    expect(
      tester.widgetList<AnimatedContainer>(containers).map((w) => w.duration),
      everyElement(Duration.zero),
    );

    final pointer = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await pointer.addPointer(location: tester.getCenter(entry));
    await tester.pump();
    final decoration =
        tester.widget<AnimatedContainer>(containers.first).decoration
            as BoxDecoration;
    expect(decoration.border, Border.all(color: AdminConsoleTheme.teal));
    await pointer.removePointer();

    await tester.tap(find.text('Checked in'));
    expect(opened, same(record));
    expect(tester.takeException(), isNull);
  });

  testWidgets('admin record states distinguish loading, failure, and empty', (
    tester,
  ) async {
    final first = Completer<List<Map<String, dynamic>>>();
    var loads = 0;
    await tester.pumpWidget(
      _app(
        StaffRecordsPage(
          title: 'Audit logs',
          adminSection: 'Administration',
          columns: const ['action'],
          load: () => loads++ == 0 ? first.future : Future.value(const []),
        ),
      ),
    );
    expect(find.text('Loading records…'), findsOneWidget);
    first.completeError(StateError('Example failure'));
    await tester.pumpAndSettle();
    expect(find.text('Could not load records'), findsOneWidget);
    await tester.tap(find.text('Refresh'));
    await tester.pumpAndSettle();
    expect(find.text('No records yet'), findsOneWidget);
  });

  testWidgets('staff widgets keep the legacy presentation unless opted in', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        StaffRecordsPage(
          title: 'Staff records',
          columns: const ['action'],
          load: () async => [],
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AdminRecordsWorkspace), findsNothing);
    expect(find.text('No records'), findsOneWidget);

    await tester.pumpWidget(
      _app(StaffEditor(title: 'Staff form', children: [], onSave: () {})),
    );
    expect(find.byType(AdminRecordsWorkspace), findsNothing);
    expect(find.text('Save'), findsOneWidget);
  });

  testWidgets(
    'pricing editor surfaces unavailable facilities without crashing',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      await tester.pumpWidget(_app(const AdminCreatePricingRuleScreen()));
      await tester.pumpAndSettle();
      expect(find.text('Create pricing rule'), findsOneWidget);
      expect(find.textContaining('Supabase is not configured'), findsOneWidget);
      final save = find.text('Save pricing rule').hitTestable();
      await tester.scrollUntilVisible(
        save,
        240,
        scrollable: find
            .descendant(
              of: find.byType(ListView),
              matching: find.byType(Scrollable),
            )
            .first,
      );
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(
        find.textContaining('multiplier of at least 10000'),
        findsOneWidget,
      );
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('missing reservation exposes only the not-found state', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const AdminReservationDetailsScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Reservation details'), findsOneWidget);
    expect(find.text('Reservation not found'), findsOneWidget);
    expect(find.text('Cancel reservation'), findsNothing);
  });
}

Widget _app(Widget child, {double textScale = 1, bool reduceMotion = false}) {
  return MaterialApp(
    theme: AdminConsoleTheme.apply(
      ThemeData(useMaterial3: true),
      reduceMotion: reduceMotion,
    ),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(
        disableAnimations: reduceMotion,
        textScaler: TextScaler.linear(textScale),
      ),
      child: child!,
    ),
    home: child,
  );
}
