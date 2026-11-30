import 'package:flutter/material.dart';

class SearchField extends StatelessWidget {
  const SearchField({this.hint = 'Search', this.onChanged, super.key});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}
