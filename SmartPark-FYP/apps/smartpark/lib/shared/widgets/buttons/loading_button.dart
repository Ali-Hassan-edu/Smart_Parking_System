import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/feedback/loading_indicator.dart';

class LoadingButton extends StatelessWidget {
  const LoadingButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading ? const LoadingIndicator(size: 18) : Text(label),
    );
  }
}
