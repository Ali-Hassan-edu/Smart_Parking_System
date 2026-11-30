import 'package:flutter/material.dart';

class VirtualLedWidget extends StatelessWidget {
  const VirtualLedWidget({this.label = 'led', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text('led placeholder');
  }
}
