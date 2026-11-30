import 'package:flutter/widgets.dart';

/// Owns a ticker. The State that creates this controller must dispose it.
class VehicleAnimationController {
  VehicleAnimationController(TickerProvider vsync)
    : controller = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 800),
      );

  final AnimationController controller;

  void dispose() => controller.dispose();
}
