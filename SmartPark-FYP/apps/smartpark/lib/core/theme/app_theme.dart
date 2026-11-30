import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/dark_theme.dart';
import 'package:smartpark/core/theme/light_theme.dart';

abstract final class AppTheme {
  static ThemeData light() => buildLightTheme();
  static ThemeData dark() => buildDarkTheme();
}
