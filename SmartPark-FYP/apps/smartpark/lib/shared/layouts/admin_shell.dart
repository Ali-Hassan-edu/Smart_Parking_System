import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/shell_menu.dart';
import 'package:smartpark/shared/navigation/staff_shell_keys.dart';
import 'package:smartpark/shared/widgets/navigation/admin_sidebar.dart';

class AdminShell extends ConsumerStatefulWidget {
  const AdminShell({required this.location, required this.child, super.key});

  final String location;
  final Widget child;

  @override
  ConsumerState<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends ConsumerState<AdminShell> {
  bool _collapsed = false;
  bool _signingOut = false;

  Future<void> _signOut() async {
    setState(() => _signingOut = true);
    try {
      await ref.read(authSessionControllerProvider.notifier).logout();
      if (mounted) context.go(RoutePaths.adminLogin);
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not sign out. Try again.')),
        );
      }
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide =
        MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    final destination = adminDestinationFor(widget.location);
    final theme = AdminConsoleTheme.apply(
      Theme.of(context),
      reduceMotion: MediaQuery.disableAnimationsOf(context),
    );
    return Theme(
      data: theme,
      child: ShellMenu(
        open: wide
            ? () => setState(() => _collapsed = !_collapsed)
            : openAdminMenu,
        child: Scaffold(
          key: adminShellKey,
          drawer: wide
              ? null
              : Drawer(
                  width: 240,
                  shape: const RoundedRectangleBorder(),
                  child: AdminSidebar(
                    location: widget.location,
                    onNavigate: () => adminShellKey.currentState?.closeDrawer(),
                  ),
                ),
          drawerEnableOpenDragGesture: !wide,
          body: Row(
            children: [
              if (wide)
                AdminSidebar(
                  location: widget.location,
                  collapsed: _collapsed,
                  onToggle: () => setState(() => _collapsed = !_collapsed),
                ),
              Expanded(
                key: const ValueKey('admin-workspace'),
                child: SafeArea(
                  bottom: false,
                  child: Column(
                    children: [
                      Material(
                        color: theme.colorScheme.surface,
                        child: Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: wide ? 20 : 6,
                            vertical: 3,
                          ),
                          child: Row(
                            children: [
                              if (!wide)
                                IconButton(
                                  tooltip: 'Open admin navigation',
                                  onPressed: openAdminMenu,
                                  icon: const Icon(Icons.menu),
                                ),
                              if (wide) ...[
                                Icon(
                                  Icons.admin_panel_settings_outlined,
                                  size: 19,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(width: 8),
                              ],
                              Expanded(
                                child: Text(
                                  wide
                                      ? 'Admin console  /  ${destination?.group ?? 'Workspace'}'
                                      : 'Admin console',
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelLarge,
                                ),
                              ),
                              IconButton(
                                tooltip: 'Sign out',
                                onPressed: _signingOut ? null : _signOut,
                                icon: _signingOut
                                    ? const SizedBox.square(
                                        dimension: 18,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )
                                    : const Icon(
                                        Icons.logout_outlined,
                                        size: 20,
                                      ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const Divider(),
                      Expanded(child: widget.child),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
