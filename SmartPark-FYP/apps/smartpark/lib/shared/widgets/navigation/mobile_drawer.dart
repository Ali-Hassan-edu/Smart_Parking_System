import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

class MobileDrawer extends StatelessWidget {
  const MobileDrawer({required this.items, super.key});

  final List<ShellDestination> items;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          for (final item in items)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () {
                Navigator.of(context).pop();
                context.go(item.path);
              },
            ),
        ],
      ),
    );
  }
}
