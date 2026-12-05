import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

class MobileDrawer extends StatelessWidget {
  const MobileDrawer({required this.items, super.key});

  final List<ShellDestination> items;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final width = MediaQuery.sizeOf(context).width;
    return Drawer(
      width: width < 360 ? width * 0.88 : 304,
      backgroundColor: AppColors.surface,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          children: [
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 12, 20, 12),
              child: Text(
                'SmartPark',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: AppColors.primary,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            for (final item in items)
              ListTile(
                leading: Icon(
                  item.icon,
                  color: location.startsWith(item.path)
                      ? AppColors.secondary
                      : AppColors.primary,
                ),
                title: Text(
                  item.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontWeight: location.startsWith(item.path)
                        ? FontWeight.w800
                        : FontWeight.w600,
                  ),
                ),
                selected: location.startsWith(item.path),
                selectedTileColor: AppColors.surfaceLow,
                onTap: () {
                  final router = GoRouter.of(context);
                  Navigator.of(context).pop();
                  router.go(item.path);
                },
              ),
          ],
        ),
      ),
    );
  }
}
