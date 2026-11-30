import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/app_logo.dart';

class AppTopbar extends StatelessWidget {
  const AppTopbar({required this.title, this.onMenu, super.key});

  final String title;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: ListTile(
        leading: onMenu == null
            ? const AppLogo(size: 18)
            : IconButton(onPressed: onMenu, icon: const Icon(Icons.menu)),
        title: Text(title),
      ),
    );
  }
}
