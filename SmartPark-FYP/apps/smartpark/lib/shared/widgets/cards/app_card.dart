import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/core/theme/app_spacing.dart';

class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, this.padding, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      child: child,
    );
    return Card(
      child: onTap == null
          ? content
          : InkWell(
              borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
              onTap: onTap,
              child: content,
            ),
    );
  }
}
