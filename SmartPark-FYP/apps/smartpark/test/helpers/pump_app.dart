import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/app/app.dart';

Future<void> pumpSmartPark(WidgetTester tester) async {
  await tester.pumpWidget(const ProviderScope(child: SmartParkApp()));
  await tester.pump();
}
