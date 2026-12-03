import 'package:flutter/material.dart';

class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.path,
    required this.icon,
    this.group = '',
  });

  final String label;
  final String path;
  final IconData icon;
  final String group;
}
