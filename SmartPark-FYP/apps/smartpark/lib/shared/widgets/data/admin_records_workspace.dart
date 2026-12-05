import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:smartpark/core/theme/admin_console_theme.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

/// Shared presentation for the admin operations, billing, and monitoring pages.
class AdminRecordsWorkspace extends StatelessWidget {
  const AdminRecordsWorkspace({
    required this.section,
    required this.title,
    required this.icon,
    required this.child,
    this.description,
    this.actions = const [],
    super.key,
  });

  final String section;
  final String title;
  final IconData icon;
  final String? description;
  final List<Widget> actions;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      backgroundColor: colors.surfaceContainerLow,
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(section),
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final gutter = constraints.maxWidth >= 720
              ? AppSpacing.xl
              : AppSpacing.md;
          return SafeArea(
            top: false,
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(gutter, gutter, gutter, 48),
                  children: [
                    StaggeredEntrance(
                      index: 0,
                      child: _PageHero(
                        section: section,
                        title: title,
                        icon: icon,
                        description: description,
                        actions: actions,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.lg),
                    child,
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

/// The gradient banner that opens every admin page.
class _PageHero extends StatelessWidget {
  const _PageHero({
    required this.section,
    required this.title,
    required this.icon,
    required this.description,
    required this.actions,
  });

  final String section;
  final String title;
  final IconData icon;
  final String? description;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final onDark = theme.copyWith(
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: Colors.white,
          foregroundColor: AdminConsoleTheme.ink,
          disabledBackgroundColor: Colors.white24,
          disabledForegroundColor: Colors.white54,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: Colors.white,
          disabledForegroundColor: Colors.white54,
          side: const BorderSide(color: Colors.white54),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(foregroundColor: AdminConsoleTheme.mint),
      ),
    );
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF0D2230), Color(0xFF123B45), Color(0xFF0F6B63)],
          stops: [0, 0.55, 1],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x290D2230),
            blurRadius: 26,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -40,
            top: -50,
            child: Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.07),
                  width: 22,
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 22, 24, 22),
            child: LayoutBuilder(
              builder: (context, constraints) {
                final wide = constraints.maxWidth >= 760;
                final text = Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.16),
                        ),
                      ),
                      child: Icon(
                        icon,
                        color: AdminConsoleTheme.mint,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            section.toUpperCase(),
                            style: const TextStyle(
                              color: AdminConsoleTheme.mint,
                              fontSize: 11,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.4,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: theme.textTheme.headlineSmall?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          ),
                          if (description != null) ...[
                            const SizedBox(height: 4),
                            Text(
                              description!,
                              style: theme.textTheme.bodyMedium?.copyWith(
                                color: Colors.white.withValues(alpha: 0.78),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                );
                final buttons = Theme(
                  data: onDark,
                  child: Wrap(
                    spacing: AppSpacing.xs,
                    runSpacing: AppSpacing.xs,
                    alignment: WrapAlignment.end,
                    children: [
                      for (final action in actions)
                        PressableScale(onTap: () {}, child: action),
                    ],
                  ),
                );
                if (actions.isEmpty) return text;
                return wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(child: text),
                          const SizedBox(width: 16),
                          Flexible(child: buttons),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [text, const SizedBox(height: 16), buttons],
                      );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class AdminRecordIcon extends StatelessWidget {
  const AdminRecordIcon(this.icon, {super.key});

  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(icon, size: 20, color: colors.onSecondaryContainer),
      ),
    );
  }
}

class AdminRecordPanel extends StatelessWidget {
  const AdminRecordPanel({
    required this.child,
    this.title,
    this.description,
    this.padding = const EdgeInsets.all(AppSpacing.md),
    super.key,
  });

  final String? title;
  final String? description;
  final EdgeInsetsGeometry padding;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      clipBehavior: Clip.antiAlias,
      elevation: 0,
      shadowColor: Colors.transparent,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: BorderSide(color: colors.outlineVariant),
      ),
      child: Padding(
        padding: padding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Semantics(
                header: true,
                child: Row(
                  children: [
                    Container(
                      width: 4,
                      height: 18,
                      margin: const EdgeInsets.only(right: 10),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            AdminConsoleTheme.mint,
                            AdminConsoleTheme.teal,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        title!,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            if (description != null) ...[
              const SizedBox(height: AppSpacing.xxs),
              Text(
                description!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
            if (title != null || description != null)
              const SizedBox(height: AppSpacing.sm),
            child,
          ],
        ),
      ),
    );
  }
}

class AdminRecordSections extends StatelessWidget {
  const AdminRecordSections({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        for (final (index, child) in children.indexed)
          StaggeredEntrance(index: index + 1, child: child),
      ],
    );
  }
}

class AdminRecordFields extends StatelessWidget {
  const AdminRecordFields({required this.children, super.key});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth >= 520
            ? (constraints.maxWidth - AppSpacing.md) / 2
            : constraints.maxWidth;
        return Wrap(
          spacing: AppSpacing.md,
          runSpacing: AppSpacing.md,
          children: [
            for (final child in children) SizedBox(width: width, child: child),
          ],
        );
      },
    );
  }
}

class AdminRecordFilters extends StatelessWidget {
  const AdminRecordFilters({
    required this.values,
    required this.selected,
    required this.onChanged,
    this.trailing = const [],
    super.key,
  });

  final List<String> values;
  final String selected;
  final ValueChanged<String> onChanged;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = adminRecordMotion(context);
    return Wrap(
      spacing: AppSpacing.xs,
      runSpacing: AppSpacing.xxs,
      children: [
        for (final value in values)
          ChoiceChip(
            label: Text(adminRecordLabel(value)),
            selected: selected == value,
            selectedColor: colors.secondaryContainer,
            labelStyle: TextStyle(
              color: selected == value
                  ? colors.onSecondaryContainer
                  : colors.onSurfaceVariant,
            ),
            chipAnimationStyle: ChipAnimationStyle(
              selectAnimation: AnimationStyle(duration: duration),
              enableAnimation: AnimationStyle(duration: duration),
            ),
            onSelected: (_) => onChanged(value),
          ),
        ...trailing,
      ],
    );
  }
}

class AdminRecordState extends StatelessWidget {
  const AdminRecordState.loading({super.key, this.title = 'Loading records…'})
    : message = null,
      icon = null,
      action = null,
      error = false;

  const AdminRecordState.empty({required this.title, this.message, super.key})
    : icon = Icons.inbox_outlined,
      action = null,
      error = false;

  const AdminRecordState.error({this.message, this.action, super.key})
    : title = 'Could not load records',
      icon = Icons.error_outline,
      error = true;

  final String title;
  final String? message;
  final IconData? icon;
  final Widget? action;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdminRecordPanel(
      child: Semantics(
        liveRegion: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: AppSpacing.lg),
          child: Column(
            spacing: AppSpacing.xs,
            children: [
              if (icon == null)
                MediaQuery.disableAnimationsOf(context)
                    ? const Icon(Icons.hourglass_empty_outlined)
                    : const SizedBox.square(
                        dimension: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
              else
                Icon(
                  icon,
                  color: error
                      ? theme.colorScheme.error
                      : theme.colorScheme.primary,
                ),
              Text(
                title,
                style: theme.textTheme.titleSmall,
                textAlign: TextAlign.center,
              ),
              if (message != null)
                Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ?action,
            ],
          ),
        ),
      ),
    );
  }
}

class AdminRecordEntry extends StatefulWidget {
  const AdminRecordEntry({
    required this.title,
    this.description,
    this.icon,
    this.onTap,
    this.selected,
    this.details = const [],
    super.key,
  });

  final String title;
  final String? description;
  final IconData? icon;
  final List<Widget> details;
  final VoidCallback? onTap;
  final bool? selected;

  @override
  State<AdminRecordEntry> createState() => _AdminRecordEntryState();
}

class _AdminRecordEntryState extends State<AdminRecordEntry> {
  bool _hovered = false;
  bool _focused = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final duration = adminRecordMotion(context);
    final highlighted = widget.onTap != null && (_hovered || _focused);
    final selected = widget.selected == true;
    final radius = BorderRadius.circular(16);
    return AnimatedContainer(
      duration: duration,
      curve: AdminConsoleTheme.easing,
      decoration: BoxDecoration(
        color: selected
            ? Color.alphaBlend(
                colors.primary.withValues(alpha: .10),
                colors.surface,
              )
            : highlighted
            ? colors.surfaceContainerLow
            : colors.surface,
        borderRadius: radius,
        border: Border.all(
          color: selected || highlighted
              ? colors.primary
              : colors.outlineVariant,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          selected: widget.selected,
          child: InkWell(
            onTap: widget.onTap,
            onHover: widget.onTap == null
                ? null
                : (value) => setState(() => _hovered = value),
            onFocusChange: widget.onTap == null
                ? null
                : (value) => setState(() => _focused = value),
            borderRadius: radius,
            splashFactory: duration == Duration.zero
                ? NoSplash.splashFactory
                : null,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.icon != null) ...[
                    AdminRecordIcon(widget.icon!),
                    const SizedBox(width: AppSpacing.sm),
                  ],
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.xxs,
                      children: [
                        Text(
                          widget.title,
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (widget.description != null)
                          Text(
                            widget.description!,
                            style: theme.textTheme.bodyMedium?.copyWith(
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        if (widget.details.isNotEmpty)
                          Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xxs),
                            child: Wrap(
                              spacing: AppSpacing.xs,
                              runSpacing: AppSpacing.xs,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              children: widget.details,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (widget.onTap != null) ...[
                    const SizedBox(width: AppSpacing.xs),
                    Icon(
                      widget.selected == null
                          ? Icons.chevron_right
                          : selected
                          ? Icons.radio_button_checked
                          : Icons.radio_button_off,
                      color: colors.primary,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class AdminRecordFacts extends StatelessWidget {
  const AdminRecordFacts(this.facts, {super.key});

  final List<(String, String)> facts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AdminRecordFields(
      children: [
        for (final (label, value) in facts)
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.xxs,
            children: [
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              Text(value, style: theme.textTheme.titleSmall),
            ],
          ),
      ],
    );
  }
}

class AdminRecordStatus extends StatelessWidget {
  const AdminRecordStatus(this.value, {super.key});

  final Object? value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final status = '${value ?? ''}'.trim().toLowerCase();
    final (background, foreground) = switch (status) {
      'critical' ||
      'denied' ||
      'failed' ||
      'offline' ||
      'faulted' => (colors.errorContainer, colors.onErrorContainer),
      'warning' ||
      'pending' ||
      'reserved' ||
      'occupied' ||
      'open' ||
      'noisy' ||
      'stuck' ||
      'overstay' ||
      'recalibrating' => (
        Color.alphaBlend(
          AdminConsoleTheme.amber.withValues(alpha: .22),
          colors.surface,
        ),
        colors.tertiary,
      ),
      'confirmed' ||
      'checked_in' ||
      'completed' ||
      'healthy' ||
      'online' ||
      'authorized' ||
      'allowed' ||
      'paid' ||
      'resolved' ||
      'enabled' ||
      'true' ||
      'credit' ||
      'empty' ||
      'available' => (colors.secondaryContainer, colors.onSecondaryContainer),
      _ => (colors.surfaceContainerHighest, colors.onSurfaceVariant),
    };
    return AnimatedContainer(
      duration: adminRecordMotion(context),
      curve: AdminConsoleTheme.easing,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(40),
      ),
      child: Text(
        adminRecordLabel(value),
        style: theme.textTheme.labelMedium?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

Duration adminRecordMotion(BuildContext context) =>
    AdminConsoleTheme.motionOf(context);

String adminRecordLabel(Object? value) {
  final raw = '${value ?? ''}'.trim();
  if (raw.isEmpty) return '—';
  return switch (raw) {
    'ev' => 'EV',
    'info' => 'Information',
    'true' => 'Enabled',
    'false' => 'Disabled',
    _ => '${raw[0].toUpperCase()}${raw.substring(1).replaceAll('_', ' ')}',
  };
}

String adminRecordDate(Object? value, {String missing = '—'}) {
  final date = DateTime.tryParse('${value ?? ''}');
  return date == null
      ? missing
      : '${DateTimeUtils.formatDate(date)} · ${DateTimeUtils.formatTime(date)}';
}

String adminRecordAmount(Object? value) {
  if (value is! num) return '—';
  return 'PKR ${NumberFormat(value % 100 == 0 ? '#,##0' : '#,##0.00', 'en_PK').format(value / 100)}';
}
