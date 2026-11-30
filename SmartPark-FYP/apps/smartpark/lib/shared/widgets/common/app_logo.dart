import 'package:flutter/material.dart';
import 'package:smartpark/core/constants/app_constants.dart';

class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppConstants.appName,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size),
    );
  }
}
