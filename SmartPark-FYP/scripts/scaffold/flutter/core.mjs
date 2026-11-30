function enumSource(className, values) {
  const body = values.map((value) => `  ${value},`).join('\n');
  return `enum ${className} {\n${body}\n}\n`;
}

const enums = [
  ['user_role.dart', 'UserRole', ['driver', 'operator', 'administrator', 'guest']],
  ['account_status.dart', 'AccountStatus', ['active', 'blocked', 'pending']],
  ['vehicle_type.dart', 'VehicleType', ['car', 'motorcycle', 'ev', 'accessible', 'vip']],
  ['slot_type.dart', 'SlotType', ['car', 'motorcycle', 'ev', 'accessible', 'vip']],
  ['slot_status.dart', 'SlotStatus', ['available', 'reserved', 'unavailable', 'outOfService']],
  ['occupancy_status.dart', 'OccupancyStatus', ['empty', 'occupied', 'unknown']],
  ['booking_status.dart', 'BookingStatus', ['pending', 'confirmed', 'checkedIn', 'completed', 'cancelled', 'expired', 'noShow']],
  ['session_status.dart', 'SessionStatus', ['authorized', 'active', 'completed', 'overstay', 'cancelled']],
  ['payment_status.dart', 'PaymentStatus', ['pending', 'completed', 'failed', 'refunded']],
  ['transaction_type.dart', 'TransactionType', ['parkingFee', 'walletTopUp', 'refund', 'adjustment']],
  ['gate_status.dart', 'GateStatus', ['closed', 'opening', 'open', 'closing', 'fault']],
  ['sensor_health_status.dart', 'SensorHealthStatus', ['healthy', 'noisy', 'stuck', 'offline', 'recalibrating']],
  ['alert_severity.dart', 'AlertSeverity', ['info', 'warning', 'critical']],
  ['notification_type.dart', 'NotificationType', ['booking', 'session', 'payment', 'alert', 'system']],
  ['simulation_mode.dart', 'SimulationMode', ['idle', 'running', 'paused', 'offline']],
  ['connection_status.dart', 'ConnectionStatus', ['online', 'offline', 'reconnecting']],
];

export function coreFiles() {
  const files = {};

  files['main.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/app/bootstrap.dart';

Future<void> main() {
  return bootstrap(AppEnvironment.production);
}
`;

  files['main_dev.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/app/bootstrap.dart';

Future<void> main() {
  return bootstrap(AppEnvironment.development);
}
`;

  files['main_demo.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/app/bootstrap.dart';

Future<void> main() {
  return bootstrap(AppEnvironment.demonstration);
}
`;

  files['app/app_environment.dart'] = `enum AppEnvironment { development, demonstration, production }

extension AppEnvironmentLabel on AppEnvironment {
  String get label => switch (this) {
        AppEnvironment.development => 'development',
        AppEnvironment.demonstration => 'demonstration',
        AppEnvironment.production => 'production',
      };

  bool get isDevelopment => this == AppEnvironment.development;
}
`;

  files['app/app_providers.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/app_config.dart';

final appEnvironmentProvider = Provider<AppEnvironment>(
  (ref) => AppEnvironment.production,
);

final appConfigProvider = Provider<AppConfig>((ref) {
  return AppConfig.forEnvironment(ref.watch(appEnvironmentProvider));
});
`;

  files['app/app_initializer.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/utils/logger.dart';

/// Startup hook. Plugin warm-up stays deferred until each service is implemented.
abstract final class AppInitializer {
  static Future<void> initialize(AppEnvironment environment) async {
    AppLogger('bootstrap').info('Starting SmartPark (\${environment.label}).');
  }
}
`;

  files['app/bootstrap.dart'] = `import 'package:flutter/widgets.dart';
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
      overrides: [
        appEnvironmentProvider.overrideWithValue(environment),
      ],
      child: const SmartParkApp(),
    ),
  );
}
`;

  files['app/app.dart'] = `import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_router.dart';
import 'package:smartpark/core/constants/app_constants.dart';
import 'package:smartpark/core/theme/app_theme.dart';
import 'package:smartpark/core/theme/app_theme_provider.dart';

class SmartParkApp extends ConsumerWidget {
  const SmartParkApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);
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
`;

  files['core/config/environment_config.dart'] = `import 'package:smartpark/app/app_environment.dart';

/// Reads compile-time configuration supplied with --dart-define.
abstract final class EnvironmentConfig {
  static const apiBaseUrl = String.fromEnvironment('API_BASE_URL');
  static const demoMode = bool.fromEnvironment('DEMO_MODE');

  static AppEnvironment resolve(AppEnvironment fallback) {
    return fallback;
  }
}
`;

  files['core/config/api_config.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/environment_config.dart';
import 'package:smartpark/core/network/api_base_url.dart';

class ApiConfig {
  const ApiConfig({
    required this.environment,
    required this.baseUrl,
    required this.connectTimeout,
    required this.receiveTimeout,
  });

  factory ApiConfig.fromEnvironment(AppEnvironment environment) {
    final defined = EnvironmentConfig.apiBaseUrl;
    return ApiConfig(
      environment: environment,
      baseUrl: defined.isNotEmpty ? defined : resolveDefaultApiBaseUrl(),
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 20),
    );
  }

  final AppEnvironment environment;
  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;
}
`;

  files['core/network/api_base_url.dart'] = `export 'package:smartpark/core/network/api_base_url_stub.dart'
    if (dart.library.html) 'package:smartpark/core/network/api_base_url_web.dart'
    if (dart.library.io) 'package:smartpark/core/network/api_base_url_io.dart';
`;

  files['core/network/api_base_url_stub.dart'] = `String resolveDefaultApiBaseUrl() => 'http://localhost:5000';
`;

  files['core/network/api_base_url_web.dart'] = `String resolveDefaultApiBaseUrl() => 'http://localhost:5000';
`;

  files['core/network/api_base_url_io.dart'] = `import 'dart:io';

String resolveDefaultApiBaseUrl() {
  if (Platform.isAndroid) {
    return 'http://10.0.2.2:5000';
  }
  return 'http://localhost:5000';
}
`;

  files['core/config/simulation_config.dart'] = `/// Tunables for a future demonstration. Phase 1 does not enforce them yet.
class SimulationConfig {
  const SimulationConfig({
    this.tickInterval = const Duration(milliseconds: 50),
    this.defaultSpeed = 1,
    this.arrivalHold = const Duration(minutes: 15),
    this.confirmingReadings = 3,
    this.reflectionBudget = const Duration(seconds: 2),
  });

  final Duration tickInterval;
  final double defaultSpeed;
  final Duration arrivalHold;
  final int confirmingReadings;
  final Duration reflectionBudget;
}
`;

  files['core/config/app_config.dart'] = `import 'package:smartpark/app/app_environment.dart';
import 'package:smartpark/core/config/api_config.dart';
import 'package:smartpark/core/config/simulation_config.dart';

class AppConfig {
  const AppConfig({
    required this.environment,
    required this.api,
    required this.simulation,
  });

  factory AppConfig.forEnvironment(AppEnvironment environment) {
    return AppConfig(
      environment: environment,
      api: ApiConfig.fromEnvironment(environment),
      simulation: const SimulationConfig(),
    );
  }

  final AppEnvironment environment;
  final ApiConfig api;
  final SimulationConfig simulation;
}
`;

  files['core/constants/app_constants.dart'] = `abstract final class AppConstants {
  static const appName = 'SmartPark';
  static const appTagline = 'Software-based intelligent parking simulation';
  static const defaultCurrency = 'USD';
  static const schemaVersion = 1;
}
`;

  files['core/constants/api_endpoints.dart'] = `abstract final class ApiEndpoints {
  static const health = '/health';
  static const auth = '/api/v1/auth';
  static const bookings = '/api/v1/bookings';
  static const sessions = '/api/v1/sessions';
  static const facilities = '/api/v1/facilities';
  static const slots = '/api/v1/slots';
  static const payments = '/api/v1/payments';
  static const wallet = '/api/v1/wallets';
  static const sensors = '/api/v1/sensors';
  static const simulation = '/api/v1/simulation';
}
`;

  files['core/constants/storage_keys.dart'] = `abstract final class StorageKeys {
  static const themeMode = 'theme_mode';
  static const lastFacilityId = 'last_facility_id';
  static const offlineEventQueue = 'offline_event_queue';
}
`;

  files['core/constants/asset_paths.dart'] = `/// Directory names reserved for later design imports.
/// They are not loaded until real asset files are added to pubspec.yaml.
abstract final class AssetPaths {
  static const brandingLogos = 'assets/branding/logos';
  static const vehicles = 'assets/images/vehicles';
  static const simulationLayouts = 'assets/simulation/layouts';
  static const mockData = 'assets/data/mock';
}
`;

  files['core/constants/socket_events.dart'] = `abstract final class SocketEvents {
  static const slotUpdated = 'slot.updated';
  static const bookingCreated = 'booking.created';
  static const bookingCancelled = 'booking.cancelled';
  static const bookingExpired = 'booking.expired';
  static const bookingCheckedIn = 'booking.checked_in';
  static const sessionStarted = 'session.started';
  static const sessionUpdated = 'session.updated';
  static const sessionCompleted = 'session.completed';
  static const gateAuthorized = 'gate.authorized';
  static const gateOpened = 'gate.opened';
  static const gateClosed = 'gate.closed';
  static const sensorReading = 'sensor.reading';
  static const sensorHeartbeat = 'sensor.heartbeat';
  static const sensorOffline = 'sensor.offline';
  static const sensorStuck = 'sensor.stuck';
  static const sensorRecalibrated = 'sensor.recalibrated';
  static const paymentCompleted = 'payment.completed';
  static const paymentFailed = 'payment.failed';
  static const parkingFull = 'parking.full';
  static const notificationCreated = 'notification.created';
  static const simulationStarted = 'simulation.started';
  static const simulationPaused = 'simulation.paused';
  static const simulationResumed = 'simulation.resumed';
  static const simulationReset = 'simulation.reset';
  static const simulationEventQueued = 'simulation.event_queued';
  static const simulationEventReplayed = 'simulation.event_replayed';
}
`;

  files['core/constants/validation_constants.dart'] = `abstract final class ValidationConstants {
  static const minPasswordLength = 8;
  static const maxPlateLength = 12;
  static const minPlateLength = 2;
}
`;

  files['core/theme/app_colors.dart'] = `import 'package:flutter/material.dart';

abstract final class AppColors {
  static const primary = Color(0xFF172B3A);
  static const accent = Color(0xFF147D78);
  static const background = Color(0xFFF5F7FA);
  static const surface = Color(0xFFFFFFFF);
  static const primaryText = Color(0xFF172B3A);
  static const secondaryText = Color(0xFF64748B);
  static const border = Color(0xFFE2E8F0);
  static const available = Color(0xFF239B63);
  static const reserved = Color(0xFFD99A28);
  static const occupied = Color(0xFFD94C4C);
  static const offline = Color(0xFF94A3B8);
  static const specialSlot = Color(0xFF7868B0);
  static const darkBackground = Color(0xFF101820);
  static const darkSurface = Color(0xFF182630);
  static const darkElevated = Color(0xFF20313D);
  static const darkPrimaryText = Color(0xFFF1F5F9);
  static const darkSecondaryText = Color(0xFFA8B8C5);
  static const darkBorder = Color(0xFF334653);
  static const darkAccent = Color(0xFF45B8AB);
}
`;

  files['core/theme/app_spacing.dart'] = `abstract final class AppSpacing {
  static const xxs = 4.0;
  static const xs = 8.0;
  static const sm = 12.0;
  static const md = 16.0;
  static const lg = 24.0;
  static const xl = 32.0;
  static const xxl = 48.0;
}
`;

  files['core/theme/app_dimensions.dart'] = `abstract final class AppDimensions {
  static const cardRadius = 16.0;
  static const buttonRadius = 12.0;
  static const inputRadius = 10.0;
  static const sidebarWidth = 264.0;
  static const sidebarCollapsedWidth = 76.0;
  static const mobileBreakpoint = 600.0;
  static const tabletBreakpoint = 1024.0;
}
`;

  files['core/theme/app_shadows.dart'] = `import 'package:flutter/material.dart';

abstract final class AppShadows {
  static const card = <BoxShadow>[
    BoxShadow(
      color: Color(0x14172B3A),
      blurRadius: 12,
      offset: Offset(0, 4),
    ),
  ];
}
`;

  files['core/theme/app_typography.dart'] = `import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';

/// Platform fonts are used until Inter font files are added.
abstract final class AppTypography {
  static TextTheme light() {
    return const TextTheme(
      headlineMedium: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      titleLarge: TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w700,
        color: AppColors.primaryText,
      ),
      titleMedium: TextStyle(
        fontSize: 16,
        fontWeight: FontWeight.w600,
        color: AppColors.primaryText,
      ),
      bodyLarge: TextStyle(fontSize: 16, color: AppColors.primaryText),
      bodyMedium: TextStyle(fontSize: 14, color: AppColors.secondaryText),
      labelLarge: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        color: AppColors.primary,
      ),
    );
  }

  static TextTheme dark() {
    return light().apply(
      bodyColor: AppColors.darkPrimaryText,
      displayColor: AppColors.darkPrimaryText,
    );
  }
}
`;

  files['core/theme/light_theme.dart'] = `import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/core/theme/app_typography.dart';

ThemeData buildLightTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.accent,
    brightness: Brightness.light,
    primary: AppColors.primary,
    secondary: AppColors.accent,
    surface: AppColors.surface,
    error: AppColors.occupied,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.background,
    textTheme: AppTypography.light(),
    dividerColor: AppColors.border,
    cardTheme: CardThemeData(
      color: AppColors.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        side: const BorderSide(color: AppColors.border),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.accent,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size.fromHeight(48),
        side: const BorderSide(color: AppColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
        borderSide: const BorderSide(color: AppColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
        borderSide: const BorderSide(color: AppColors.border),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.background,
      foregroundColor: AppColors.primaryText,
      elevation: 0,
      centerTitle: false,
    ),
  );
}
`;

  files['core/theme/dark_theme.dart'] = `import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/core/theme/app_typography.dart';

ThemeData buildDarkTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: AppColors.darkAccent,
    brightness: Brightness.dark,
    primary: AppColors.darkPrimaryText,
    secondary: AppColors.darkAccent,
    surface: AppColors.darkSurface,
    error: AppColors.occupied,
  );
  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: AppColors.darkBackground,
    textTheme: AppTypography.dark(),
    dividerColor: AppColors.darkBorder,
    cardTheme: CardThemeData(
      color: AppColors.darkSurface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
        side: const BorderSide(color: AppColors.darkBorder),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.darkAccent,
        foregroundColor: AppColors.darkBackground,
        minimumSize: const Size.fromHeight(48),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.buttonRadius),
        ),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: AppColors.darkElevated,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
        borderSide: const BorderSide(color: AppColors.darkBorder),
      ),
    ),
    appBarTheme: const AppBarTheme(
      backgroundColor: AppColors.darkBackground,
      foregroundColor: AppColors.darkPrimaryText,
      elevation: 0,
    ),
  );
}
`;

  files['core/theme/app_theme.dart'] = `import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/dark_theme.dart';
import 'package:smartpark/core/theme/light_theme.dart';

abstract final class AppTheme {
  static ThemeData light() => buildLightTheme();
  static ThemeData dark() => buildDarkTheme();
}
`;

  files['core/theme/app_theme_provider.dart'] = `import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ThemeModeController extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  void setMode(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeController, ThemeMode>(
  ThemeModeController.new,
);
`;

  files['core/routing/auth_guard.dart'] = `import 'package:smartpark/core/routing/route_paths.dart';

/// Release builds deny protected routes until authentication exists.
/// Debug and profile builds stay open so the screen gallery can be reviewed.
abstract final class AuthGuard {
  static String? redirect({
    required bool isRelease,
    required String location,
  }) {
    if (!isRelease) {
      return null;
    }
    if (location == RoutePaths.login || location == RoutePaths.adminLogin) {
      return null;
    }
    return RoutePaths.login;
  }
}
`;

  files['core/routing/role_guard.dart'] = `import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/route_paths.dart';

/// Fail-closed role check. Phase 1 has no authenticated session to evaluate.
abstract final class RoleGuard {
  static String? redirect({
    required bool isRelease,
    required UserRole requiredRole,
    required String location,
  }) {
    if (!isRelease || requiredRole.name.isEmpty) {
      return null;
    }
    if (location == RoutePaths.login || location == RoutePaths.adminLogin) {
      return null;
    }
    return RoutePaths.login;
  }
}
`;

  files['core/network/api_response.dart'] = `class ApiResponse<T> {
  const ApiResponse({
    required this.statusCode,
    this.data,
    this.message,
  });

  final int statusCode;
  final T? data;
  final String? message;

  bool get isSuccess => statusCode >= 200 && statusCode < 300;
}
`;

  files['core/network/api_exception.dart'] = `import 'package:dio/dio.dart';

class ApiException implements Exception {
  ApiException({required this.message, this.statusCode});

  factory ApiException.fromDio(DioException error) {
    final statusCode = error.response?.statusCode;
    return ApiException(
      message: error.message ?? 'Request failed.',
      statusCode: statusCode,
    );
  }

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
`;

  files['core/network/auth_interceptor.dart'] = `import 'package:dio/dio.dart';

/// Never attaches a credential. Authentication is not implemented in Phase 1.
class AuthInterceptor extends Interceptor {
  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers.remove('Authorization');
    handler.next(options);
  }
}
`;

  files['core/network/logging_interceptor.dart'] = `import 'package:dio/dio.dart';
import 'package:smartpark/core/utils/logger.dart';

class LoggingInterceptor extends Interceptor {
  final AppLogger _logger = const AppLogger('http');

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _logger.info('\${options.method} \${options.uri}');
    handler.next(options);
  }
}
`;

  files['core/network/error_interceptor.dart'] = `import 'package:dio/dio.dart';

class ErrorInterceptor extends Interceptor {
  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    handler.next(err);
  }
}
`;

  files['core/network/api_client.dart'] = `import 'package:dio/dio.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/network/api_response.dart';

class ApiClient {
  ApiClient(this.dio);

  final Dio dio;

  Future<ApiResponse<T>> get<T>(
    String path, {
    T Function(Object? json)? parse,
  }) async {
    try {
      final response = await dio.get<Object>(path);
      return ApiResponse<T>(
        statusCode: response.statusCode ?? 0,
        data: parse == null ? null : parse(response.data),
      );
    } on DioException catch (error) {
      throw ApiException.fromDio(error);
    }
  }
}
`;

  files['core/network/network_info.dart'] = `import 'package:connectivity_plus/connectivity_plus.dart';

class NetworkInfo {
  NetworkInfo(this.connectivity);

  final Connectivity connectivity;

  Future<bool> get isOnline async {
    final results = await connectivity.checkConnectivity();
    return results.any((result) => result != ConnectivityResult.none);
  }
}
`;

  files['core/network/socket_connection_state.dart'] = `enum SocketConnectionState { disconnected, connecting, connected, error }
`;

  files['core/network/socket_service.dart'] = `import 'package:smartpark/core/network/socket_connection_state.dart';

/// Socket.io wiring is deferred. Phase 1 does not open a socket.
class SocketService {
  SocketService({required this.baseUrl});

  final String baseUrl;
  SocketConnectionState state = SocketConnectionState.disconnected;

  void connect() {
    throw UnimplementedError(
      'Socket connection is not implemented in Phase 1.',
    );
  }

  void disconnect() {
    state = SocketConnectionState.disconnected;
  }
}
`;

  files['core/storage/storage_interface.dart'] = `abstract interface class KeyValueStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
  Future<void> delete(String key);
}
`;

  files['core/storage/offline_event_store.dart'] = `abstract interface class OfflineEventStore {
  Future<void> enqueue(Map<String, Object?> event);
  Future<List<Map<String, Object?>>> pending();
  Future<void> markProcessed(String eventId);
}
`;

  files['core/storage/secure_storage_service.dart'] = `import 'package:smartpark/core/storage/storage_interface.dart';

class SecureStorageService implements KeyValueStore {
  const SecureStorageService();

  @override
  Future<String?> read(String key) {
    throw UnimplementedError(
      'Secure storage read is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> write(String key, String value) {
    throw UnimplementedError(
      'Secure storage write is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> delete(String key) {
    throw UnimplementedError(
      'Secure storage delete is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/preferences_service.dart'] = `import 'package:smartpark/core/storage/storage_interface.dart';

class PreferencesService implements KeyValueStore {
  const PreferencesService();

  @override
  Future<String?> read(String key) {
    throw UnimplementedError(
      'Preferences read is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> write(String key, String value) {
    throw UnimplementedError(
      'Preferences write is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> delete(String key) {
    throw UnimplementedError(
      'Preferences delete is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/local_database.dart'] = `/// Android persistence will use sqflite. Web and Windows use separate stores.
class LocalDatabase {
  const LocalDatabase();

  Future<void> open() {
    throw UnimplementedError(
      'Local database open is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/android_event_store.dart'] = `import 'package:smartpark/core/storage/offline_event_store.dart';

class AndroidEventStore implements OfflineEventStore {
  const AndroidEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Android SQLite event storage is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/web_event_store.dart'] = `import 'package:smartpark/core/storage/offline_event_store.dart';

class WebEventStore implements OfflineEventStore {
  const WebEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Web offline event storage is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/windows_event_store.dart'] = `import 'package:smartpark/core/storage/offline_event_store.dart';

class WindowsEventStore implements OfflineEventStore {
  const WindowsEventStore();

  @override
  Future<void> enqueue(Map<String, Object?> event) {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<List<Map<String, Object?>>> pending() {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }

  @override
  Future<void> markProcessed(String eventId) {
    throw UnimplementedError(
      'Windows offline event storage is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/storage/storage_factory_stub.dart'] = `import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/web_event_store.dart';

OfflineEventStore createOfflineEventStore() => const WebEventStore();
`;

  files['core/storage/storage_factory_web.dart'] = `import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/web_event_store.dart';

OfflineEventStore createOfflineEventStore() => const WebEventStore();
`;

  files['core/storage/storage_factory_io.dart'] = `import 'dart:io';

import 'package:smartpark/core/storage/android_event_store.dart';
import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/windows_event_store.dart';

OfflineEventStore createOfflineEventStore() {
  if (Platform.isAndroid) {
    return const AndroidEventStore();
  }
  return const WindowsEventStore();
}
`;

  files['core/storage/storage_factory.dart'] = `export 'package:smartpark/core/storage/storage_factory_stub.dart'
    if (dart.library.html) 'package:smartpark/core/storage/storage_factory_web.dart'
    if (dart.library.io) 'package:smartpark/core/storage/storage_factory_io.dart';
`;

  files['core/errors/app_exception.dart'] = `class AppException implements Exception {
  AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
`;

  files['core/errors/failures.dart'] = `sealed class Failure {
  const Failure(this.message);

  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Network request failed.']);
}

class StorageFailure extends Failure {
  const StorageFailure([super.message = 'Local storage is unavailable.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure([super.message = 'The submitted values are invalid.']);
}

class NotImplementedFailure extends Failure {
  const NotImplementedFailure([
    super.message = 'This operation is not implemented in Phase 1.',
  ]);
}
`;

  files['core/errors/error_messages.dart'] = `abstract final class ErrorMessages {
  static const notImplemented = 'This operation is not implemented in Phase 1.';
  static const unavailable = 'SmartPark could not complete that request.';
}
`;

  files['core/errors/error_handler.dart'] = `import 'package:smartpark/core/errors/app_exception.dart';
import 'package:smartpark/core/errors/error_messages.dart';
import 'package:smartpark/core/errors/failures.dart';
import 'package:smartpark/core/network/api_exception.dart';

abstract final class ErrorHandler {
  static Failure toFailure(Object error) {
    if (error is Failure) {
      return error;
    }
    if (error is ApiException) {
      return NetworkFailure(error.message);
    }
    if (error is AppException) {
      return ValidationFailure(error.message);
    }
    if (error is UnimplementedError) {
      return NotImplementedFailure(error.message ?? ErrorMessages.notImplemented);
    }
    return const NotImplementedFailure(ErrorMessages.unavailable);
  }
}
`;

  files['core/utils/logger.dart'] = `import 'package:flutter/foundation.dart';

class AppLogger {
  const AppLogger(this.name);

  final String name;

  void info(String message) => debugPrint('[\$name] \$message');

  void error(String message) => debugPrint('[\$name] ERROR \$message');
}
`;

  files['core/utils/json.dart'] = `import 'package:smartpark/core/utils/money.dart';

abstract final class Json {
  static String string(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! String) {
      throw FormatException('Expected string for $key.');
    }
    return value;
  }

  static String? optionalString(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value == null) {
      return null;
    }
    if (value is! String) {
      throw FormatException('Expected string for $key.');
    }
    return value;
  }

  static int integer(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! int) {
      throw FormatException('Expected int for $key.');
    }
    return value;
  }

  static bool boolean(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! bool) {
      throw FormatException('Expected bool for $key.');
    }
    return value;
  }

  static DateTime utc(Map<String, dynamic> json, String key) {
    return DateTime.parse(string(json, key)).toUtc();
  }

  static DateTime? optionalUtc(Map<String, dynamic> json, String key) {
    final value = optionalString(json, key);
    if (value == null || value.isEmpty) {
      return null;
    }
    return DateTime.parse(value).toUtc();
  }

  static T enumeration<T extends Enum>(
    List<T> values,
    Map<String, dynamic> json,
    String key,
  ) {
    final name = string(json, key);
    for (final value in values) {
      if (value.name == name) {
        return value;
      }
    }
    throw FormatException('Unknown value for $key.');
  }

  static Money money(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! Map) {
      throw FormatException('Expected money object for $key.');
    }
    return Money.fromJson(Map<String, dynamic>.from(value));
  }

  static List<String> stringList(Map<String, dynamic> json, String key) {
    final value = json[key];
    if (value is! List) {
      throw FormatException('Expected list for $key.');
    }
    final items = <String>[];
    for (final item in value) {
      if (item is! String) {
        throw FormatException('Expected string list for $key.');
      }
      items.add(item);
    }
    return items;
  }
}
`;

  files['core/utils/money.dart'] = `import 'package:smartpark/core/constants/app_constants.dart';

/// Monetary amount in minor currency units. 1050 USD minor units is 10.50.
class Money {
  const Money(this.minorUnits, {this.currencyCode = AppConstants.defaultCurrency});

  factory Money.fromJson(Map<String, dynamic> json) {
    final minorUnits = json['minorUnits'];
    final currencyCode = json['currencyCode'];
    if (minorUnits is! int) {
      throw const FormatException('Expected integer minorUnits.');
    }
    return Money(
      minorUnits,
      currencyCode: currencyCode is String && currencyCode.isNotEmpty
          ? currencyCode
          : AppConstants.defaultCurrency,
    );
  }

  final int minorUnits;
  final String currencyCode;

  Map<String, dynamic> toJson() => {
        'minorUnits': minorUnits,
        'currencyCode': currencyCode,
      };
}
`;

  files['core/utils/validators.dart'] = `import 'package:smartpark/core/constants/validation_constants.dart';

abstract final class Validators {
  static final RegExp _email = RegExp(r'^[^@\\s]+@[^@\\s]+\\.[^@\\s]+$');

  static String? email(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'Email is required.';
    }
    if (!_email.hasMatch(text)) {
      return 'Enter a valid email address.';
    }
    return null;
  }

  static String? password(String? value) {
    final text = value ?? '';
    if (text.length < ValidationConstants.minPasswordLength) {
      return 'Use at least 8 characters.';
    }
    return null;
  }

  static String? plateNumber(String? value) {
    final text = value?.trim() ?? '';
    if (text.length < ValidationConstants.minPlateLength ||
        text.length > ValidationConstants.maxPlateLength) {
      return 'Enter a valid plate number.';
    }
    return null;
  }

  static String? requiredText(String? value, {required String label}) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required.';
    }
    return null;
  }
}
`;

  files['core/utils/date_time_utils.dart'] = `import 'package:intl/intl.dart';

abstract final class DateTimeUtils {
  static DateTime asUtc(DateTime value) => value.toUtc();

  static String isoUtc(DateTime value) => value.toUtc().toIso8601String();

  static String formatDate(DateTime value, {String locale = 'en_US'}) {
    return DateFormat.yMMMd(locale).format(value.toLocal());
  }

  static String formatTime(DateTime value, {String locale = 'en_US'}) {
    return DateFormat.jm(locale).format(value.toLocal());
  }
}
`;

  files['core/utils/currency_formatter.dart'] = `import 'package:intl/intl.dart';
import 'package:smartpark/core/constants/app_constants.dart';

class CurrencyFormatter {
  const CurrencyFormatter({
    this.currencyCode = AppConstants.defaultCurrency,
    this.locale = 'en_US',
  });

  final String currencyCode;
  final String locale;

  String formatMinorUnits(int minorUnits) {
    final major = minorUnits / 100;
    return NumberFormat.simpleCurrency(
      name: currencyCode,
      locale: locale,
    ).format(major);
  }
}
`;

  files['core/utils/duration_formatter.dart'] = `abstract final class DurationFormatter {
  static String hoursAndMinutes(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours == 0) {
      return '$minutes min';
    }
    return '$hours h $minutes min';
  }
}
`;

  files['core/utils/responsive_utils.dart'] = `import 'package:flutter/widgets.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';

enum AppBreakpoint { mobile, tablet, desktop }

abstract final class ResponsiveUtils {
  static AppBreakpoint of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppDimensions.tabletBreakpoint) {
      return AppBreakpoint.desktop;
    }
    if (width >= AppDimensions.mobileBreakpoint) {
      return AppBreakpoint.tablet;
    }
    return AppBreakpoint.mobile;
  }
}
`;

  files['core/utils/uuid_utils.dart'] = `import 'package:uuid/uuid.dart';

abstract final class UuidUtils {
  static const Uuid _uuid = Uuid();

  static String eventId() => _uuid.v4();
}
`;

  files['core/utils/extensions.dart'] = `extension DateTimeUtc on DateTime {
  DateTime get asUtc => isUtc ? this : toUtc();
}

extension TextTrim on String {
  String get trimmed => trim();
}
`;

  files['core/services/connectivity_service.dart'] = `import 'package:smartpark/core/enums/connection_status.dart';
import 'package:smartpark/core/network/network_info.dart';

class ConnectivityService {
  const ConnectivityService(this.networkInfo);

  final NetworkInfo networkInfo;

  Future<ConnectionStatus> current() async {
    final online = await networkInfo.isOnline;
    return online ? ConnectionStatus.online : ConnectionStatus.offline;
  }
}
`;

  files['core/services/clock_service.dart'] = `/// Wall clock for display formatting. Simulation time uses SimulationClock.
class ClockService {
  const ClockService();

  DateTime nowUtc() => DateTime.now().toUtc();
}
`;

  files['core/services/notification_service.dart'] = `class NotificationService {
  const NotificationService();

  Future<void> show(String title, String body) {
    throw UnimplementedError(
      'Notification display is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/services/permission_service.dart'] = `class PermissionService {
  const PermissionService();

  Future<bool> requestCamera() {
    throw UnimplementedError(
      'Camera permission is not requested in Phase 1.',
    );
  }
}
`;

  files['core/services/pdf_service.dart'] = `class PdfService {
  const PdfService();

  Future<List<int>> buildReceipt(String receiptId) {
    throw UnimplementedError(
      'PDF generation is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/services/excel_service.dart'] = `class ExcelService {
  const ExcelService();

  Future<List<int>> exportRows({
    required String sheetName,
    required List<String> headers,
    required List<List<Object?>> rows,
  }) {
    throw UnimplementedError(
      'Spreadsheet export is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/services/qr_service.dart'] = `import 'package:flutter/widgets.dart';
import 'package:qr_flutter/qr_flutter.dart';

class QrService {
  const QrService();

  Widget buildTicketCode(String payload, {double size = 200}) {
    return QrImageView(data: payload, size: size);
  }

  Future<String?> scan() {
    throw UnimplementedError(
      'Camera QR scanning is not implemented in Phase 1.',
    );
  }
}
`;

  files['core/providers/api_provider.dart'] = `import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_providers.dart';
import 'package:smartpark/core/network/api_client.dart';
import 'package:smartpark/core/network/auth_interceptor.dart';
import 'package:smartpark/core/network/error_interceptor.dart';
import 'package:smartpark/core/network/logging_interceptor.dart';

final apiClientProvider = Provider<ApiClient>((ref) {
  final config = ref.watch(appConfigProvider);
  final dio = Dio(
    BaseOptions(
      baseUrl: config.api.baseUrl,
      connectTimeout: config.api.connectTimeout,
      receiveTimeout: config.api.receiveTimeout,
      headers: const {'Accept': 'application/json'},
    ),
  );
  dio.interceptors.addAll([
    AuthInterceptor(),
    LoggingInterceptor(),
    ErrorInterceptor(),
  ]);
  ref.onDispose(dio.close);
  return ApiClient(dio);
});
`;

  files['core/providers/storage_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/storage/offline_event_store.dart';
import 'package:smartpark/core/storage/preferences_service.dart';
import 'package:smartpark/core/storage/secure_storage_service.dart';
import 'package:smartpark/core/storage/storage_factory.dart';

final secureStorageProvider = Provider<SecureStorageService>(
  (ref) => const SecureStorageService(),
);

final preferencesProvider = Provider<PreferencesService>(
  (ref) => const PreferencesService(),
);

final offlineEventStoreProvider = Provider<OfflineEventStore>(
  (ref) => createOfflineEventStore(),
);
`;

  files['core/providers/connectivity_provider.dart'] = `import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/network_info.dart';
import 'package:smartpark/core/services/connectivity_service.dart';

final networkInfoProvider = Provider<NetworkInfo>(
  (ref) => NetworkInfo(Connectivity()),
);

final connectivityServiceProvider = Provider<ConnectivityService>(
  (ref) => ConnectivityService(ref.watch(networkInfoProvider)),
);
`;

  files['core/providers/socket_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/app/app_providers.dart';
import 'package:smartpark/core/network/socket_service.dart';

final socketServiceProvider = Provider<SocketService>((ref) {
  final config = ref.watch(appConfigProvider);
  return SocketService(baseUrl: config.api.baseUrl);
});
`;

  files['core/providers/clock_provider.dart'] = `import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/services/clock_service.dart';

final clockServiceProvider = Provider<ClockService>(
  (ref) => const ClockService(),
);
`;

  files['l10n/app_en.arb'] = `{
  "@@locale": "en",
  "appTitle": "SmartPark",
  "@appTitle": {
    "description": "Application title"
  }
}
`;

  for (const [fileName, className, values] of enums) {
    const comment = className === 'SlotStatus'
        ? '/// Commercial reservation state. Physical occupancy uses OccupancyStatus.\n'
        : '';
    files['core/enums/' + fileName] = comment + enumSource(className, values);
  }

  return files;
}
