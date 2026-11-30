import 'package:flutter/widgets.dart';

class ScreenPreviewEntry {
  const ScreenPreviewEntry({
    required this.id,
    required this.group,
    required this.title,
    required this.location,
    required this.builder,
  });

  final String id;
  final String group;
  final String title;
  final String location;
  final WidgetBuilder builder;
}
