import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/inputs/search_field.dart';

class TableFilters extends StatelessWidget {
  const TableFilters({this.onSearch, super.key});

  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    return SearchField(hint: 'Filter rows', onChanged: onSearch);
  }
}
