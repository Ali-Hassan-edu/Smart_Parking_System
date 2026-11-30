import 'package:flutter/material.dart';

class TimeInput extends StatelessWidget {
  const TimeInput({
    required this.label,
    this.controller,
    this.onChanged,
    this.validator,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      readOnly: true,
      decoration: InputDecoration(labelText: label),
    );
  }
}
