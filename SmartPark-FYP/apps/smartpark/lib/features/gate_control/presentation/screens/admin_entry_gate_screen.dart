import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminEntryGateScreen extends StatelessWidget {
  const AdminEntryGateScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Gate control',
      title: 'Entry gate',
    );
  }
}
