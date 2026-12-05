import 'package:flutter/foundation.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/route_paths.dart';

abstract final class AuthGuard {
  static String? redirect({
    required bool signedIn,
    required UserRole? role,
    required String location,
    bool restoring = false,
  }) {
    if (location.startsWith('/dev')) {
      return null;
    }
    return RoleGuard.redirect(
      signedIn: signedIn,
      role: role,
      requiredRole: UserRole.driver,
      location: location,
      restoring: restoring,
    );
  }

  static String homeFor(UserRole? role) {
    switch (role) {
      case UserRole.administrator:
        return kIsWeb ? RoutePaths.adminDashboard : RoutePaths.staffOnWeb;
      case UserRole.operator:
        return kIsWeb ? RoutePaths.operatorDashboard : RoutePaths.staffOnWeb;
      case UserRole.driver:
        return RoutePaths.driverHome;
      case UserRole.guest:
      case null:
        return RoutePaths.login;
    }
  }
}

abstract final class RoleGuard {
  static String? redirect({
    required bool signedIn,
    required UserRole? role,
    required UserRole requiredRole,
    required String location,
    bool restoring = false,
  }) {
    if (location.startsWith('/dev') || location == RoutePaths.adminLogin) {
      return null;
    }
    // A page reload starts before the saved session is read; wait on the splash and come back here.
    if (restoring) {
      return Uri(
        path: RoutePaths.splash,
        queryParameters: {'from': location},
      ).toString();
    }
    if (!kIsWeb &&
        (requiredRole == UserRole.administrator ||
            requiredRole == UserRole.operator)) {
      return RoutePaths.staffOnWeb;
    }
    if (!signedIn || role == null || role == UserRole.guest) {
      return RoutePaths.login;
    }
    if (role != requiredRole) {
      return AuthGuard.homeFor(role);
    }
    return null;
  }
}

/// Where the splash continues after the session is restored: the page that was reloaded, if it is an app page.
String? returnPathFrom(Uri uri) {
  final from = uri.queryParameters['from'];
  if (from == null ||
      !from.startsWith('/') ||
      from.startsWith('//') ||
      from.startsWith(RoutePaths.splash)) {
    return null;
  }
  return from;
}
