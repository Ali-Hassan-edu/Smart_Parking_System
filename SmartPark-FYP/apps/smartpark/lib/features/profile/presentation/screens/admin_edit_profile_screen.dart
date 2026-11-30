import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class AdminEditProfileScreen extends StatelessWidget {
  const AdminEditProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Profile',
      title: 'Edit administrator profile',
    );
  }
}
