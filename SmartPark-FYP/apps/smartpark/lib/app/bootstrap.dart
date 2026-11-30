import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app.dart';
import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/app/app_initializer.dart';
import 'package:smartpark/app/app_providers.dart';

Future<void> bootstrap(AppEnvironment environment) async {
  WidgetsFlutterBinding.ensureInitialized();
  await AppInitializer.initialize(environment);
  runApp(
    ProviderScope(
      overrides: [appEnvironmentProvider.overrideWithValue(environment)],
      child: const SmartParkApp(),
    ),
  );
}
