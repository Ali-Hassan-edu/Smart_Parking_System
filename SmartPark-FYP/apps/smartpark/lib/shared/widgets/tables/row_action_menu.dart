import 'package:flutter/material.dart';

class RowAction {
  const RowAction({required this.label, required this.onSelected});

  final String label;
  final VoidCallback onSelected;
}

class RowActionMenu extends StatelessWidget {
  const RowActionMenu({required this.actions, super.key});

  final List<RowAction> actions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      onSelected: (index) => actions[index].onSelected(),
      itemBuilder: (context) => [
        for (var index = 0; index < actions.length; index++)
          PopupMenuItem<int>(value: index, child: Text(actions[index].label)),
      ],
    );
  }
}
