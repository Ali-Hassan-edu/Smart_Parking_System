import 'package:flutter/material.dart';

class TablePagination extends StatelessWidget {
  const TablePagination({
    required this.page,
    required this.pageCount,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  final int page;
  final int pageCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(onPressed: onPrevious, icon: const Icon(Icons.chevron_left)),
        Text('Page $page of $pageCount'),
        IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}
