import 'package:flutter/widgets.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';

enum AppBreakpoint { mobile, tablet, desktop }

abstract final class ResponsiveUtils {
  static AppBreakpoint of(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width >= AppDimensions.tabletBreakpoint) {
      return AppBreakpoint.desktop;
    }
    if (width >= AppDimensions.mobileBreakpoint) {
      return AppBreakpoint.tablet;
    }
    return AppBreakpoint.mobile;
  }
}
