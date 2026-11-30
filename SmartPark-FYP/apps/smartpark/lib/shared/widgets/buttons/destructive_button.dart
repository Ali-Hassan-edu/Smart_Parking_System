import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';

class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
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
    final button = FilledButton(
      style: FilledButton.styleFrom(backgroundColor: AppColors.occupied),
      onPressed: onPressed,
      child: Text(label),
    );
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}
