import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/shared/widgets/brand/smartpark_mark.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';

const _rail = Color(0xFF0D2230);
const _railRaised = Color(0xFF163243);
const _mint = Color(0xFF9EEBD7);
const _railText = Color(0xFFB9CBD1);

/// Finds the destination whose path is the longest prefix of [location].
ShellDestination? destinationFor(
  List<ShellDestination> items,
  String location,
) {
  ShellDestination? best;
  for (final item in items) {
    if ((location == item.path || location.startsWith('${item.path}/')) &&
        (best == null || item.path.length > best.path.length)) {
      best = item;
    }
  }
  return best;
}

/// The navigation rail shared by the admin console and the operator desk.
class StaffSidebar extends ConsumerWidget {
  const StaffSidebar({
    required this.items,
    required this.location,
    required this.consoleLabel,
    required this.profilePath,
    this.collapsed = false,
    this.onToggle,
    this.onNavigate,
    super.key,
  });

  final List<ShellDestination> items;
  final String location;
  final String consoleLabel;
  final String profilePath;
  final bool collapsed;
  final VoidCallback? onToggle;
  final VoidCallback? onNavigate;

  void _go(BuildContext context, String path) {
    final router = GoRouter.of(context);
    onNavigate?.call();
    if (location != path) router.go(path);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final active = destinationFor(items, location);
    final duration = MediaQuery.disableAnimationsOf(context)
        ? Duration.zero
        : const Duration(milliseconds: 240);
    return AnimatedContainer(
      width: collapsed ? 76 : 240,
      duration: duration,
      curve: Curves.easeOutCubic,
      clipBehavior: Clip.hardEdge,
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFF0F2A39), _rail],
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: SafeArea(
          right: false,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final narrow = collapsed || constraints.maxWidth < 180;
              return Column(
                children: [
                  _Header(
                    narrow: narrow,
                    consoleLabel: consoleLabel,
                    collapsed: collapsed,
                    onToggle: onToggle,
                  ),
                  Expanded(
                    child: ListView(
                      key: PageStorageKey('nav-$consoleLabel'),
                      padding: const EdgeInsets.fromLTRB(10, 4, 10, 12),
                      children: [
                        for (var index = 0; index < items.length; index++) ...[
                          if (index == 0 ||
                              items[index].group != items[index - 1].group)
                            narrow
                                ? const Padding(
                                    padding: EdgeInsets.symmetric(vertical: 6),
                                    child: Divider(
                                      color: Color(0xFF26475A),
                                      height: 1,
                                    ),
                                  )
                                : Padding(
                                    padding: const EdgeInsets.fromLTRB(
                                      10,
                                      16,
                                      0,
                                      6,
                                    ),
                                    child: AnimatedDefaultTextStyle(
                                      duration: duration,
                                      style: TextStyle(
                                        color:
                                            active?.group == items[index].group
                                            ? _mint
                                            : _railText.withValues(alpha: 0.7),
                                        fontSize: 10.5,
                                        fontWeight: FontWeight.w800,
                                        letterSpacing: 1.3,
                                      ),
                                      child: Text(
                                        items[index].group.toUpperCase(),
                                        maxLines: 1,
                                        overflow: TextOverflow.clip,
                                      ),
                                    ),
                                  ),
                          _Tile(
                            destination: items[index],
                            selected: active == items[index],
                            narrow: narrow,
                            onTap: () => _go(context, items[index].path),
                          ),
                        ],
                      ],
                    ),
                  ),
                  _AccountFooter(
                    narrow: narrow,
                    onProfile: () => _go(context, profilePath),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({
    required this.narrow,
    required this.consoleLabel,
    required this.collapsed,
    required this.onToggle,
  });

  final bool narrow;
  final String consoleLabel;
  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final logo = DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(11),
        boxShadow: const [BoxShadow(color: Color(0x5514C8B0), blurRadius: 14)],
      ),
      child: const SmartParkMark(size: 38),
    );
    final toggle = onToggle == null
        ? null
        : IconButton(
            tooltip: collapsed ? 'Expand navigation' : 'Collapse navigation',
            onPressed: onToggle,
            color: _mint,
            style: IconButton.styleFrom(
              backgroundColor: Colors.white.withValues(alpha: 0.06),
            ),
            icon: AnimatedRotation(
              turns: collapsed ? 0.5 : 0,
              duration: const Duration(milliseconds: 240),
              child: const Icon(Icons.chevron_left_rounded),
            ),
          );
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 14, 10, 10),
      child: narrow
          ? Column(
              children: [
                logo,
                if (toggle != null) ...[const SizedBox(height: 8), toggle],
              ],
            )
          : Row(
              children: [
                logo,
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SmartPark',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w900,
                          fontSize: 17,
                          letterSpacing: -0.3,
                        ),
                      ),
                      Text(
                        consoleLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _mint,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                ?toggle,
              ],
            ),
    );
  }
}

class _Tile extends StatefulWidget {
  const _Tile({
    required this.destination,
    required this.selected,
    required this.narrow,
    required this.onTap,
  });

  final ShellDestination destination;
  final bool selected;
  final bool narrow;
  final VoidCallback onTap;

  @override
  State<_Tile> createState() => _TileState();
}

class _TileState extends State<_Tile> {
  var _hovered = false;
  var _focused = false;
  var _pressed = false;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final duration = still ? Duration.zero : const Duration(milliseconds: 200);
    final selected = widget.selected;
    final lit = _hovered || _focused;
    final foreground = selected
        ? Colors.white
        : lit
        ? _mint
        : _railText;
    final tile = Semantics(
      label: widget.destination.label,
      selected: selected,
      button: true,
      child: AnimatedScale(
        scale: _pressed ? 0.97 : 1,
        duration: still ? Duration.zero : const Duration(milliseconds: 110),
        child: AnimatedContainer(
          duration: duration,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.only(bottom: 3),
          transform: Matrix4.translationValues(
            lit && !selected && !widget.narrow ? 3 : 0,
            0,
            0,
          ),
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    colors: [Color(0xFF14776F), Color(0xFF0F5A57)],
                  )
                : null,
            color: selected
                ? null
                : lit
                ? _railRaised
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: _focused ? _mint : Colors.transparent),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x5514776F),
                      blurRadius: 14,
                      offset: Offset(0, 5),
                    ),
                  ]
                : const [],
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(12),
            onTap: widget.onTap,
            onHover: (value) => setState(() => _hovered = value),
            onFocusChange: (value) => setState(() => _focused = value),
            onTapDown: (_) => setState(() => _pressed = true),
            onTapCancel: () => setState(() => _pressed = false),
            onTapUp: (_) => setState(() => _pressed = false),
            child: ExcludeSemantics(
              child: SizedBox(
                height: 44,
                child: Row(
                  mainAxisAlignment: widget.narrow
                      ? MainAxisAlignment.center
                      : MainAxisAlignment.start,
                  children: [
                    if (!widget.narrow)
                      AnimatedContainer(
                        duration: duration,
                        width: 3,
                        height: selected ? 22 : 0,
                        margin: const EdgeInsets.only(left: 2, right: 9),
                        decoration: BoxDecoration(
                          color: _mint,
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    AnimatedScale(
                      scale: selected ? 1.12 : 1,
                      duration: duration,
                      child: Icon(
                        widget.destination.icon,
                        color: selected ? _mint : foreground,
                        size: 20,
                      ),
                    ),
                    if (!widget.narrow) ...[
                      const SizedBox(width: 12),
                      Expanded(
                        child: AnimatedDefaultTextStyle(
                          duration: duration,
                          style: TextStyle(
                            color: foreground,
                            fontSize: 13.5,
                            fontWeight: selected
                                ? FontWeight.w800
                                : FontWeight.w500,
                          ),
                          child: Text(
                            widget.destination.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ),
                      AnimatedOpacity(
                        opacity: selected ? 1 : 0,
                        duration: duration,
                        child: const Padding(
                          padding: EdgeInsets.only(right: 8),
                          child: Icon(
                            Icons.chevron_right_rounded,
                            size: 18,
                            color: _mint,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
    return widget.narrow
        ? Tooltip(message: widget.destination.label, child: tile)
        : tile;
  }
}

class _AccountFooter extends ConsumerStatefulWidget {
  const _AccountFooter({required this.narrow, required this.onProfile});

  final bool narrow;
  final VoidCallback onProfile;

  @override
  ConsumerState<_AccountFooter> createState() => _AccountFooterState();
}

class _AccountFooterState extends ConsumerState<_AccountFooter> {
  var _signingOut = false;

  Future<void> _signOut() async {
    final confirmed = await confirmStaffSignOut(context);
    if (!confirmed || !mounted) return;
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
        : 'Staff member';
    final initials = name
        .split(RegExp(r'\s+'))
        .where((part) => part.isNotEmpty)
        .take(2)
        .map((part) => part[0].toUpperCase())
        .join();
    final avatar = CircleAvatar(
      radius: 17,
      backgroundColor: _mint,
      child: Text(
        initials,
        style: const TextStyle(
          color: AppColors.primary,
          fontWeight: FontWeight.w900,
          fontSize: 13,
        ),
      ),
    );
    final signOut = IconButton(
      tooltip: 'Sign out',
      onPressed: _signingOut ? null : _signOut,
      style: IconButton.styleFrom(
        foregroundColor: const Color(0xFFFFB4AB),
        backgroundColor: const Color(0x22FF6B6B),
      ),
      icon: _signingOut
          ? const SizedBox.square(
              dimension: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Color(0xFFFFB4AB),
              ),
            )
          : const Icon(Icons.logout_rounded, size: 19),
    );
    return Container(
      margin: const EdgeInsets.fromLTRB(10, 4, 10, 12),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.08)),
      ),
      child: widget.narrow
          ? Column(
              children: [
                Tooltip(
                  message: 'Profile',
                  child: InkWell(
                    customBorder: const CircleBorder(),
                    onTap: widget.onProfile,
                    child: avatar,
                  ),
                ),
                const SizedBox(height: 6),
                signOut,
              ],
            )
          : Row(
              children: [
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(10),
                    onTap: widget.onProfile,
                    child: Padding(
                      padding: const EdgeInsets.all(2),
                      child: Row(
                        children: [
                          avatar,
                          const SizedBox(width: 9),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700,
                                    fontSize: 13,
                                  ),
                                ),
                                Text(
                                  DateTimeUtils.words(
                                    session?.role.name ?? 'staff',
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: _mint,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                signOut,
              ],
            ),
    );
  }
}

/// Asks a staff member to confirm before ending the session.
Future<bool> confirmStaffSignOut(BuildContext context) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      icon: const Icon(Icons.logout_rounded, color: AppColors.occupied),
      title: const Text('Sign out?'),
      content: const Text(
        'You will return to the staff sign-in page. Open gate requests stay in the queue.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: const Text('Stay signed in'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: AppColors.occupied),
          onPressed: () => Navigator.pop(context, true),
          child: const Text('Sign out'),
        ),
      ],
    ),
  );
  return confirmed == true;
}
