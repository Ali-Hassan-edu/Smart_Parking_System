import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/common/menu_tiles.dart';
import 'package:smartpark/shared/widgets/forms/change_password_sheet.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';
import 'package:smartpark/shared/widgets/navigation/staff_sidebar.dart';

class StaffShortcut {
  const StaffShortcut(
    this.icon,
    this.label,
    this.subtitle,
    this.path,
    this.color,
  );

  final IconData icon;
  final String label;
  final String subtitle;
  final String path;
  final Color color;
}

/// Profile and account settings for administrators and operators.
class StaffProfileView extends ConsumerStatefulWidget {
  const StaffProfileView({
    required this.fallbackName,
    required this.scope,
    required this.permissions,
    required this.shortcuts,
    super.key,
  });

  final String fallbackName;
  final String scope;
  final List<String> permissions;
  final List<StaffShortcut> shortcuts;

  @override
  ConsumerState<StaffProfileView> createState() => _StaffProfileViewState();
}

class _StaffProfileViewState extends ConsumerState<StaffProfileView> {
  var _signingOut = false;

  Future<void> _signOut() async {
    if (_signingOut || !await confirmStaffSignOut(context) || !mounted) return;
    setState(() => _signingOut = true);
    final router = GoRouter.of(context);
    final messenger = ScaffoldMessenger.of(context);
    try {
      await ref.read(authSessionControllerProvider.notifier).logout();
      router.go(RoutePaths.adminLogin);
    } catch (_) {
      messenger.showSnackBar(
        const SnackBar(content: Text('Could not sign out. Try again.')),
      );
    } finally {
      if (mounted) setState(() => _signingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionControllerProvider).session;
    final name = session?.fullName.trim().isNotEmpty == true
        ? session!.fullName.trim()
        : widget.fallbackName;
    final role = DateTimeUtils.words(session?.role.name ?? 'staff');
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    var order = 0;
    Widget step(Widget child) => Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: StaggeredEntrance(index: order++, child: child),
    );
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 920),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
            children: [
              step(
                HeroBanner(
                  eyebrow: '$role · signed in',
                  title: name,
                  subtitle: session?.email ?? '',
                  icon: Icons.verified_user_outlined,
                  trailing: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0.6, end: 1),
                    duration: const Duration(milliseconds: 650),
                    curve: Curves.elasticOut,
                    builder: (context, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: CircleAvatar(
                      radius: 30,
                      backgroundColor: AppColors.secondaryContainer,
                      child: Text(
                        initials.isEmpty ? '?' : initials,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 20,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ),
                  ),
                  footer: Text(
                    widget.scope,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                ),
              ),
              step(
                LayoutBuilder(
                  builder: (context, constraints) {
                    final wide = constraints.maxWidth >= 700;
                    final details = SectionCard(
                      title: 'Account details',
                      icon: Icons.badge_outlined,
                      child: Column(
                        children: [
                          _Fact('Name', name),
                          _Fact('Email', session?.email ?? '-'),
                          _Fact('Role', role, highlight: true),
                          const _Fact('Status', 'Active', good: true),
                        ],
                      ),
                    );
                    final access = SectionCard(
                      title: 'What this role can do',
                      icon: Icons.shield_outlined,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          for (final item in widget.permissions)
                            Padding(
                              padding: const EdgeInsets.only(bottom: 10),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    size: 18,
                                    color: AppColors.available,
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(child: Text(item)),
                                ],
                              ),
                            ),
                        ],
                      ),
                    );
                    return wide
                        ? IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(child: details),
                                const SizedBox(width: 16),
                                Expanded(child: access),
                              ],
                            ),
                          )
                        : Column(
                            children: [
                              details,
                              const SizedBox(height: 16),
                              access,
                            ],
                          );
                  },
                ),
              ),
              if (widget.shortcuts.isNotEmpty)
                step(
                  MenuGroup(
                    title: 'Shortcuts',
                    children: [
                      for (final item in widget.shortcuts)
                        MenuTile(
                          icon: item.icon,
                          label: item.label,
                          subtitle: item.subtitle,
                          color: item.color,
                          onTap: () => context.go(item.path),
                        ),
                    ],
                  ),
                ),
              step(
                MenuGroup(
                  title: 'Settings',
                  children: [
                    MenuTile(
                      icon: Icons.lock_outline,
                      label: 'Change password',
                      subtitle: 'Set a new password for staff sign-in',
                      color: AppColors.accent,
                      onTap: () => showChangePasswordSheet(context),
                    ),
                    MenuTile(
                      icon: Icons.motion_photos_on_outlined,
                      label: 'Animations',
                      subtitle: MediaQuery.disableAnimationsOf(context)
                          ? 'Reduced, following your system setting'
                          : 'On. Turn on "reduce motion" in your system to calm them.',
                      color: AppColors.specialSlot,
                    ),
                    MenuTile(
                      icon: Icons.info_outline,
                      label: 'About SmartPark',
                      subtitle: 'Version and demo notice',
                      color: AppColors.outline,
                      onTap: () => showAboutDialog(
                        context: context,
                        applicationName: 'SmartPark',
                        applicationVersion: '1.0.0',
                        applicationLegalese:
                            'Smart Parking Management System. Payments use a demo wallet only.',
                      ),
                    ),
                  ],
                ),
              ),
              step(
                MenuGroup(
                  title: 'Session',
                  children: [
                    MenuTile(
                      icon: Icons.logout_rounded,
                      label: _signingOut ? 'Signing out…' : 'Sign out',
                      subtitle: 'Return to the staff sign-in page',
                      destructive: true,
                      onTap: _signingOut ? null : _signOut,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(
    this.label,
    this.value, {
    this.highlight = false,
    this.good = false,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool good;

  @override
  Widget build(BuildContext context) {
    final valueWidget = highlight || good
        ? Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
            decoration: BoxDecoration(
              color: (good ? AppColors.available : AppColors.accent).withValues(
                alpha: 0.12,
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              value,
              style: TextStyle(
                fontWeight: FontWeight.w800,
                fontSize: 12,
                color: good ? AppColors.available : AppColors.secondary,
              ),
            ),
          )
        : Flexible(
            child: SelectableText(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
          );
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          SizedBox(
            width: 90,
            child: Text(
              label,
              style: const TextStyle(color: AppColors.secondaryText),
            ),
          ),
          const Spacer(),
          valueWidget,
        ],
      ),
    );
  }
}
