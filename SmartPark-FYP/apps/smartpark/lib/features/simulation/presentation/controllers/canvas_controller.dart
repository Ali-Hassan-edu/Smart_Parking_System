import 'package:flutter/widgets.dart';

class CanvasController {
  Matrix4 transform = Matrix4.identity();

  void reset() {
    transform = Matrix4.identity();
  }
}
