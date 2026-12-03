import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';

class AppBackButton extends StatelessWidget {
  const AppBackButton({super.key});

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Back',
      onPressed: () {
        if (context.canPop()) {
          context.pop();
          return;
        }
        final path = GoRouterState.of(context).uri.path;
        if (path.startsWith('/admin') || path.startsWith('/simulation')) {
          context.go(RoutePaths.adminDashboard);
        } else if (path.startsWith('/operator')) {
          context.go(RoutePaths.operatorDashboard);
        } else {
          context.go(RoutePaths.driverHome);
        }
      },
      icon: const Icon(Icons.arrow_back),
    );
  }
}
