import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/navigation/driver_bottom_navigation.dart';

class DriverShell extends StatelessWidget {
  const DriverShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      body: child,
      bottomNavigationBar: wide ? null : const DriverBottomNavigation(),
    );
  }
}
