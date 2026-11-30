import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/widgets/navigation/app_topbar.dart';
import 'package:smartpark/shared/widgets/navigation/mobile_drawer.dart';
import 'package:smartpark/shared/widgets/navigation/operator_sidebar.dart';

class OperatorShell extends StatefulWidget {
  const OperatorShell({required this.child, super.key});

  final Widget child;

  @override
  State<OperatorShell> createState() => _OperatorShellState();
}

class _OperatorShellState extends State<OperatorShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    return Scaffold(
      key: _scaffoldKey,
      drawer: wide ? null : const MobileDrawer(items: destinations),
      body: Row(
        children: [
          if (wide)
            OperatorSidebar(
              collapsed: _collapsed,
              onToggle: () => setState(() => _collapsed = !_collapsed),
            ),
          Expanded(
            child: Column(
              children: [
                AppTopbar(
                  title: 'Operator',
                  onMenu: wide
                      ? null
                      : () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
