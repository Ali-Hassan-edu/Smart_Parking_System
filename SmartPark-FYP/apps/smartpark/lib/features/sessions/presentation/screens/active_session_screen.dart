import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ActiveSessionScreen extends StatelessWidget {
  const ActiveSessionScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Sessions',
      title: 'Active session',
      subtitle: sessionId,
    );
  }
}
