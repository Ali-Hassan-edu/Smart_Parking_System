import 'package:flutter_test/flutter_test.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';

void main() {
  test('a signed-out driver route goes to login', () {
    expect(
      AuthGuard.redirect(
        signedIn: false,
        role: null,
        location: RoutePaths.driverHome,
      ),
      RoutePaths.login,
    );
  });

  test('a driver cannot enter the administrator shell', () {
    expect(
      RoleGuard.redirect(
        signedIn: true,
        role: UserRole.driver,
        requiredRole: UserRole.administrator,
        location: RoutePaths.adminDashboard,
      ),
      RoutePaths.driverHome,
    );
  });

  test('the screen gallery stays outside authentication', () {
    expect(
      AuthGuard.redirect(
        signedIn: false,
        role: null,
        location: RoutePaths.devGallery,
      ),
      isNull,
    );
  });
}
