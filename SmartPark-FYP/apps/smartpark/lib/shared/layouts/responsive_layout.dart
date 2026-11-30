import 'package:flutter/material.dart';
import 'package:smartpark/core/utils/responsive_utils.dart';
import 'package:smartpark/shared/layouts/desktop_layout.dart';
import 'package:smartpark/shared/layouts/mobile_layout.dart';
import 'package:smartpark/shared/layouts/tablet_layout.dart';

class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    required this.mobile,
    required this.tablet,
    required this.desktop,
    super.key,
  });

  final Widget mobile;
  final Widget tablet;
  final Widget desktop;

  @override
  Widget build(BuildContext context) {
    return switch (ResponsiveUtils.of(context)) {
      AppBreakpoint.mobile => MobileLayout(child: mobile),
      AppBreakpoint.tablet => TabletLayout(child: tablet),
      AppBreakpoint.desktop => DesktopLayout(child: desktop),
    };
  }
}
