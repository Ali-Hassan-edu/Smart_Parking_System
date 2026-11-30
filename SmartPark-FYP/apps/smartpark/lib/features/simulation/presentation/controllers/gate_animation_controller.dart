import 'package:flutter/widgets.dart';

/// Visual gate motion only. Authorization stays on the backend.
class GateAnimationController {
  GateAnimationController(TickerProvider vsync)
    : controller = AnimationController(
        vsync: vsync,
        duration: const Duration(milliseconds: 600),
      );

  final AnimationController controller;

  void dispose() => controller.dispose();
}
