import 'package:flutter/material.dart';

/// Opens the shell drawer from a screen that has its own scaffold.
class ShellMenu extends InheritedWidget {
  const ShellMenu({required this.open, required super.child, super.key});

  final VoidCallback open;

  static void openOf(BuildContext context, {VoidCallback? fallback}) {
    final menu = context.getInheritedWidgetOfExactType<ShellMenu>();
    if (menu != null) {
      menu.open();
      return;
    }
    fallback?.call();
  }

  @override
  bool updateShouldNotify(ShellMenu oldWidget) => open != oldWidget.open;
}
