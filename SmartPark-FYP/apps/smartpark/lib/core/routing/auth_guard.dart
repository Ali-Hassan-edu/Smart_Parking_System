import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/route_paths.dart';

abstract final class AuthGuard {
  static String? redirect({
    required bool signedIn,
    required UserRole? role,
    required String location,
  }) {
    if (location.startsWith('/dev')) {
      return null;
    }
    return RoleGuard.redirect(
      signedIn: signedIn,
      role: role,
      requiredRole: UserRole.driver,
      location: location,
    );
  }

  static String homeFor(UserRole? role) {
    switch (role) {
      case UserRole.administrator:
        return RoutePaths.adminDashboard;
      case UserRole.operator:
        return RoutePaths.operatorDashboard;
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
  }) {
    if (location.startsWith('/dev') || location == RoutePaths.adminLogin) {
      return null;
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
