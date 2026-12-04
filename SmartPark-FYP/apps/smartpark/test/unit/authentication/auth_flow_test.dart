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

  test('a driver on the phone cannot open the administrator shell', () {
    expect(
      RoleGuard.redirect(
        signedIn: true,
        role: UserRole.driver,
        requiredRole: UserRole.administrator,
        location: RoutePaths.adminDashboard,
      ),
      RoutePaths.staffOnWeb,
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

  test('a reload waits on the splash while the saved session is read, then returns to the page', () {
    final target = AuthGuard.redirect(
      signedIn: false,
      role: null,
      location: '/driver/bookings?tab=past',
      restoring: true,
    );
    expect(target, isNotNull);
    final uri = Uri.parse(target!);
    expect(uri.path, RoutePaths.splash);
    expect(returnPathFrom(uri), '/driver/bookings?tab=past');
  });

  test('the splash only returns to pages inside the app', () {
    expect(returnPathFrom(Uri.parse('/splash?from=https://example.com')), isNull);
    expect(returnPathFrom(Uri.parse('/splash?from=//example.com')), isNull);
    expect(returnPathFrom(Uri.parse('/splash')), isNull);
  });
}
