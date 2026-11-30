import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_router.dart';
import 'package:smartpark/core/constants/app_constants.dart';
import 'package:smartpark/core/network/live_events.dart';
import 'package:smartpark/core/theme/app_theme.dart';
import 'package:smartpark/core/theme/app_theme_provider.dart';

class SmartParkApp extends ConsumerWidget {
  const SmartParkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
    ref.watch(liveConnectionProvider);
    return MaterialApp.router(
      title: AppConstants.appName,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: themeMode,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
