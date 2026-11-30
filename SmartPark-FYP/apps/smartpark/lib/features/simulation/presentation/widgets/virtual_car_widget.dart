import 'package:flutter/material.dart';

class VirtualCarWidget extends StatelessWidget {
  const VirtualCarWidget({this.label = 'car', super.key});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Text('car placeholder');
  }
}
