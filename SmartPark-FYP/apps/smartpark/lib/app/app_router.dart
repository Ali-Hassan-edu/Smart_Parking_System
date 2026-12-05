import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/app/app_routes.dart';
import 'package:smartpark/core/routing/admin_routes.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/dev_routes.dart';
import 'package:smartpark/core/routing/driver_routes.dart';
import 'package:smartpark/core/routing/operator_routes.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/routing/simulation_routes.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/authentication/presentation/states/auth_session_state.dart';
import 'package:smartpark/shared/layouts/admin_shell.dart';
import 'package:smartpark/shared/layouts/driver_shell.dart';
import 'package:smartpark/shared/layouts/operator_shell.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

GoRouter createAppRouter(Ref ref) {
  final refresh = ValueNotifier<int>(0);
  ref.listen(authSessionControllerProvider, (_, _) => refresh.value++);
  ref.onDispose(refresh.dispose);
  AuthSessionState readAuth() => ref.read(authSessionControllerProvider);
  return GoRouter(
    initialLocation: RoutePaths.splash,
    refreshListenable: refresh,
    routes: [
      GoRoute(
        path: RoutePaths.root,
        redirect: (context, state) => RoutePaths.splash,
      ),
      ...buildPublicRoutes(readAuth),
      ShellRoute(
        redirect: (context, state) {
          final auth = readAuth();
          return AuthGuard.redirect(
            signedIn: auth.signedIn,
            role: auth.session?.role,
            location: state.uri.toString(),
            restoring: auth.isLoading && auth.session == null,
          );
        },
        builder: (context, state, child) => DriverShell(child: child),
        routes: driverRoutes,
      ),
      ShellRoute(
        redirect: (context, state) {
          final auth = readAuth();
          return RoleGuard.redirect(
            signedIn: auth.signedIn,
            role: auth.session?.role,
            requiredRole: UserRole.administrator,
            location: state.uri.toString(),
            restoring: auth.isLoading && auth.session == null,
          );
        },
        builder: (context, state, child) =>
            AdminShell(location: state.uri.path, child: child),
        routes: [...adminRoutes, ...simulationRoutes],
      ),
      ShellRoute(
        redirect: (context, state) {
          final auth = readAuth();
          return RoleGuard.redirect(
            signedIn: auth.signedIn,
            role: auth.session?.role,
            requiredRole: UserRole.operator,
            location: state.uri.toString(),
            restoring: auth.isLoading && auth.session == null,
          );
        },
        builder: (context, state, child) => OperatorShell(child: child),
        routes: operatorRoutes,
      ),
      ...buildDevRoutes(),
    ],
    errorBuilder: (context, state) {
      return PlaceholderScreen(
        feature: 'Navigation',
        title: 'Page not available',
        subtitle: state.uri.path,
      );
    },
  );
}

final appRouterProvider = Provider<GoRouter>((ref) => createAppRouter(ref));
