import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminSessionDetailsScreen extends StatelessWidget {
  const AdminSessionDetailsScreen({this.sessionId, super.key});

  final String? sessionId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Sessions',
      title: 'Session details',
      subtitle: sessionId,
    );
  }
}
