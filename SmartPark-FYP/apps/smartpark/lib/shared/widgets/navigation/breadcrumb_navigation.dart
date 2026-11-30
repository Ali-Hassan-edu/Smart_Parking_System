import 'package:flutter/material.dart';

class BreadcrumbNavigation extends StatelessWidget {
  const BreadcrumbNavigation({required this.items, super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Text(items.join(' / '));
  }
}
