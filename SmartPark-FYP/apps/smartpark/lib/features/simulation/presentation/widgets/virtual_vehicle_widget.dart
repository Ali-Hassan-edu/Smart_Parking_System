import 'package:flutter/material.dart';

class VirtualVehicleWidget extends StatelessWidget {
  const VirtualVehicleWidget({this.label = 'vehicle', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text('vehicle placeholder');
  }
}
