import 'package:flutter/material.dart';

class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    this.onPressed,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.tonal(onPressed: onPressed, child: Text(label));
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
