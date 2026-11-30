import 'package:flutter/material.dart';

class VirtualSensorWidget extends StatelessWidget {
  const VirtualSensorWidget({this.label = 'sensor', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text('sensor placeholder');
  }
}
