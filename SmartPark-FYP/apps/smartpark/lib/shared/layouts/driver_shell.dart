import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/shared/navigation/driver_side_menu.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/widgets/motion/screen_entrance.dart';
import 'package:smartpark/shared/widgets/navigation/driver_bottom_navigation.dart';

class DriverShell extends StatelessWidget {
  const DriverShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return ShellMenu(
      open: openDriverMenu,
      child: Scaffold(
        key: driverMenuKey,
        drawer: const DriverSideMenu(),
        drawerEnableOpenDragGesture: true,
        body: ScreenEntrance(
          token: GoRouterState.of(context).uri.toString(),
          child: child,
        ),
        bottomNavigationBar: wide ? null : const DriverBottomNavigation(),
      ),
    );
  }
}
