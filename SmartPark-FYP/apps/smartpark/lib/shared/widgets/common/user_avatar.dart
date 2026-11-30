import 'package:flutter/material.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.label, this.radius = 18, super.key});

  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = label.isEmpty ? '?' : label.substring(0, 1).toUpperCase();
    return CircleAvatar(radius: radius, child: Text(initial));
  }
}
