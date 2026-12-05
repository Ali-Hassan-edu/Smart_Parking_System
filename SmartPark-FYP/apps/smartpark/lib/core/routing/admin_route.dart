import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';

/// Keep route IDs, deep links, and browser history in GoRouter; only the
/// incoming page's presentation changes.
GoRoute adminRoute({
  required String path,
  required String name,
  required GoRouterWidgetBuilder builder,
}) => GoRoute(
  path: path,
  name: name,
  pageBuilder: (context, state) {
    final child = builder(context, state);
    if (MediaQuery.disableAnimationsOf(context)) {
      return NoTransitionPage(key: state.pageKey, name: name, child: child);
    }
    return CustomTransitionPage(
      key: state.pageKey,
      name: name,
      transitionDuration: AdminConsoleTheme.reveal,
      reverseTransitionDuration: AdminConsoleTheme.fast,
      child: child,
      transitionsBuilder: (context, animation, _, child) {
        if (MediaQuery.disableAnimationsOf(context)) return child;
        final progress = animation.drive(
          CurveTween(curve: AdminConsoleTheme.easing),
        );
        return FadeTransition(
          opacity: progress,
          child: SlideTransition(
            position: progress.drive(
              Tween(begin: const Offset(0, .012), end: Offset.zero),
            ),
            child: child,
          ),
        );
      },
    );
  },
);
