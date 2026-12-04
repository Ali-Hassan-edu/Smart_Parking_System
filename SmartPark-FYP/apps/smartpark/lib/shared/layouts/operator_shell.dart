import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/navigation/mobile_drawer.dart';
import 'package:smartpark/shared/widgets/navigation/operator_sidebar.dart';

class OperatorShell extends StatefulWidget {
  const OperatorShell({required this.child, super.key});

  final Widget child;

  @override
  State<OperatorShell> createState() => _OperatorShellState();
}

class _OperatorShellState extends State<OperatorShell> {
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    return ShellMenu(
      open: openOperatorMenu,
      child: Scaffold(
        key: operatorShellKey,
        drawer: wide ? null : const MobileDrawer(items: destinations),
        drawerEnableOpenDragGesture: !wide,
        body: Row(
          children: [
            if (wide)
              OperatorSidebar(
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
