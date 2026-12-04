import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/navigation/admin_sidebar.dart';
import 'package:smartpark/shared/widgets/navigation/mobile_drawer.dart';

class AdminShell extends StatefulWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    return ShellMenu(
      open: openAdminMenu,
      child: Scaffold(
        key: adminShellKey,
        drawer: wide ? null : const MobileDrawer(items: destinations),
        drawerEnableOpenDragGesture: !wide,
        body: Row(
          children: [
            if (wide)
              AdminSidebar(
                collapsed: _collapsed,
                onToggle: () => setState(() => _collapsed = !_collapsed),
              ),
            Expanded(
              child: SafeArea(
                top: false,
                bottom: false,
                child: widget.child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
