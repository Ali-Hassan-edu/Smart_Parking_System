import 'package:flutter/material.dart';

class VirtualGateWidget extends StatelessWidget {
  const VirtualGateWidget({this.label = 'gate', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text('gate placeholder');
  }
}
