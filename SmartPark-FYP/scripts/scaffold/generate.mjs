import fs from 'node:fs';
import path from 'node:path';
import { assertCatalog } from './catalog.mjs';
import { coreFiles } from './flutter/core.mjs';
import { featureFiles } from './flutter/features.mjs';
import { screenFiles } from './flutter/screens.mjs';
import { simulationFiles } from './flutter/simulation.mjs';
import { widgetFiles } from './flutter/widgets.mjs';

const root = path.resolve(import.meta.dirname, '../..');
const app = path.join(root, 'apps', 'smartpark');
const lib = path.join(app, 'lib');

function writeFile(fullPath, content) {
  fs.mkdirSync(path.dirname(fullPath), { recursive: true });
  const text = content.length === 0 || content.endsWith('\n') ? content : `${content}\n`;
  fs.writeFileSync(fullPath, text, 'utf8');
}

const assetDirs = [
  'assets/branding/logos',
  'assets/branding/app_icons',
  'assets/images/onboarding',
  'assets/images/facilities',
  'assets/images/vehicles',
  'assets/images/placeholders',
  'assets/images/empty_states',
  'assets/icons/navigation',
  'assets/icons/parking',
  'assets/icons/vehicles',
  'assets/icons/sensors',
  'assets/icons/payments',
  'assets/fonts',
  'assets/animations',
  'assets/illustrations',
  'assets/simulation/vehicles',
  'assets/simulation/parking_bays',
  'assets/simulation/gates',
  'assets/simulation/sensors',
  'assets/simulation/road_markings',
  'assets/simulation/guidance',
  'assets/simulation/layouts',
  'assets/simulation/scenarios',
  'assets/data/mock',
  'assets/data/seed',
];

assertCatalog();

const dartFiles = {
  ...coreFiles(),
  ...widgetFiles(),
  ...screenFiles(),
  ...featureFiles(),
  ...simulationFiles(),
};

for (const [relativePath, content] of Object.entries(dartFiles)) {
  writeFile(path.join(lib, relativePath), content);
}

for (const directory of assetDirs) {
  writeFile(path.join(app, directory, '.gitkeep'), '');
}

const tests = {
  'test/unit/core/validators_test.dart': `import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/utils/validators.dart';

void main() {
  test('email validator rejects an empty address', () {
    expect(Validators.email(''), 'Email is required.');
  });

  test('email validator accepts a normal address', () {
    expect(Validators.email('driver@smartpark.local'), isNull);
  });

  test('password validator enforces the minimum length', () {
    expect(Validators.password('short'), isNotNull);
    expect(Validators.password('long-enough'), isNull);
  });
}
`,
  'test/unit/core/currency_formatter_test.dart': `import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/utils/currency_formatter.dart';

void main() {
  test('formats minor units as major currency', () {
    final formatted = const CurrencyFormatter().formatMinorUnits(1050);
    expect(formatted, contains('10.50'));
  });
}
`,
  'test/unit/simulation/simulation_clock_test.dart': `import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/domain/engines/simulation_clock.dart';

void main() {
  test('a paused clock does not advance', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1, 8));
    clock.advance(const Duration(minutes: 10));
    expect(clock.now, DateTime.utc(2026, 1, 1, 8));
  });

  test('a resumed clock advances by the speed multiplier', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1, 8));
    clock.setSpeed(2);
    clock.resume();
    clock.advance(const Duration(minutes: 10));
    expect(clock.now, DateTime.utc(2026, 1, 1, 8, 20));
  });

  test('jumpTo sets an exact UTC time', () {
    final clock = SimulationClock(start: DateTime.utc(2026, 1, 1));
    clock.jumpTo(DateTime.utc(2026, 6, 1, 12));
    expect(clock.now, DateTime.utc(2026, 6, 1, 12));
    expect(clock.now.isUtc, isTrue);
  });
}
`,
  'test/unit/bookings/create_booking_test.dart': `import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_local_datasource.dart';
import 'package:smartpark/features/bookings/data/datasources/booking_remote_datasource.dart';
import 'package:smartpark/features/bookings/data/repositories/booking_repository_impl.dart';
import 'package:smartpark/features/bookings/domain/entities/booking_request.dart';
import 'package:smartpark/features/bookings/domain/usecases/create_booking.dart';

void main() {
  test('create booking does not pretend to succeed', () {
    final useCase = CreateBooking(
      BookingRepositoryImpl(
        remote: BookingRemoteDataSource(ApiClient(Dio())),
        local: const BookingLocalDataSource(),
      ),
    );
    expect(
      () => useCase.call(
        BookingRequest(
          facilityId: 'demo-facility',
          slotId: 'demo-slot',
          vehicleId: 'demo-vehicle',
          scheduledStart: DateTime.utc(2026, 1, 1, 9),
          scheduledEnd: DateTime.utc(2026, 1, 1, 10),
        ),
      ),
      throwsUnimplementedError,
    );
  });
}
`,
  'test/widget/authentication/login_screen_test.dart': `import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/authentication/presentation/screens/login_screen.dart';

void main() {
  testWidgets('login screen shows its placeholder title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: LoginScreen()));
    expect(find.text('Login'), findsWidgets);
  });
}
`,
  'test/widget/driver/driver_home_screen_test.dart': `import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/driver_dashboard/presentation/screens/driver_home_screen.dart';

void main() {
  testWidgets('driver home shows its placeholder title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: DriverHomeScreen()));
    expect(find.text('Home'), findsWidgets);
  });
}
`,
  'test/widget/admin/admin_dashboard_screen_test.dart': `import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/admin_dashboard/presentation/screens/admin_dashboard_screen.dart';

void main() {
  testWidgets('admin dashboard shows its placeholder title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: AdminDashboardScreen()));
    expect(find.text('Dashboard'), findsWidgets);
  });
}
`,
  'test/widget/operator/operator_dashboard_screen_test.dart': `import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/operator_dashboard/presentation/screens/operator_dashboard_screen.dart';

void main() {
  testWidgets('operator dashboard shows its placeholder title', (tester) async {
    await tester.pumpWidget(const MaterialApp(home: OperatorDashboardScreen()));
    expect(find.text('Operator dashboard'), findsWidgets);
  });
}
`,
  'test/widget/simulation/simulation_canvas_test.dart': `import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/features/simulation/presentation/painters/parking_lot_painter.dart';
import 'package:smartpark/features/simulation/presentation/widgets/simulation_canvas.dart';

void main() {
  testWidgets('simulation canvas paints a lot outline', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: SimulationCanvas())),
    );
    expect(
      find.byWidgetPredicate(
        (widget) => widget is CustomPaint && widget.painter is ParkingLotPainter,
      ),
      findsOneWidget,
    );
  });
}
`,
  'test/helpers/pump_app.dart': `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/app/app.dart';

Future<void> pumpSmartPark(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: SmartParkApp()));
  await tester.pump();
}
`,
  'test/fixtures/demo_ids.dart': `abstract final class DemoIds {
  static const facilityId = 'demo-facility';
  static const slotId = 'demo-slot';
  static const vehicleId = 'demo-vehicle';
  static const bookingId = 'demo-booking';
  static const sessionId = 'demo-session';
  static const receiptId = 'demo-receipt';
  static const sensorId = 'demo-sensor';
  static const alertId = 'demo-alert';
}
`,
  'test/mocks/unimplemented_api.dart': `import 'package:smartpark/core/errors/failures.dart';

Failure unimplementedResult() {
  return const NotImplementedFailure();
}
`,
};

const skipped = [
  ['test/unit/authentication/auth_flow_test.dart', 'authentication flow'],
  ['test/unit/parking/slot_separation_test.dart', 'reservation and occupancy separation'],
  ['test/unit/billing/duplicate_charge_test.dart', 'duplicate charge prevention'],
  ['test/unit/prediction/historical_average_test.dart', 'historical-average prediction'],
  ['test/unit/simulation/sensor_reading_test.dart', 'three consecutive matching readings'],
  ['test/unit/simulation/event_queue_test.dart', 'event queue persistence'],
  ['test/unit/simulation/event_replay_test.dart', 'offline event replay'],
  ['test/unit/simulation/scenario_engine_test.dart', 'scenario execution'],
];

for (const [relativePath, name] of skipped) {
  const file = relativePath.split('/').pop().replace('.dart', '');
  tests[relativePath] = `import 'package:flutter_test/flutter_test.dart';

void main() {
  test('${name}', () {}, skip: 'TODO(phase-2): ${name} is not implemented.');
}
`;
  void file;
}

const integration = [
  'authentication_flow_test.dart',
  'booking_flow_test.dart',
  'parking_lifecycle_test.dart',
  'qr_validation_test.dart',
  'simulated_payment_test.dart',
  'offline_sync_test.dart',
  'sensor_failure_test.dart',
  'role_navigation_test.dart',
];

for (const fileName of integration) {
  const title = fileName.replace('_test.dart', '').replaceAll('_', ' ');
  tests[`integration_test/${fileName}`] = `import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('${title}', (tester) async {}, skip: true);
}
`;
}

for (const [relativePath, content] of Object.entries(tests)) {
  writeFile(path.join(app, relativePath), content);
}

console.log(`Wrote ${Object.keys(dartFiles).length} Dart library files and ${Object.keys(tests).length} test files.`);
