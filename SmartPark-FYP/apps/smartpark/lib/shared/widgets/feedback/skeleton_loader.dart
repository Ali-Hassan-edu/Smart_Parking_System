import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';

class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({
    this.height = 16,
    this.width = double.infinity,
    super.key,
  });

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
      ),
    );
  }
}
