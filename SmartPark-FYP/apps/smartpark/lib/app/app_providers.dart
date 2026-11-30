import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/app_config.dart';

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.production,
);

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.forEnvironment(ref.watch(appEnvironmentProvider));
});
