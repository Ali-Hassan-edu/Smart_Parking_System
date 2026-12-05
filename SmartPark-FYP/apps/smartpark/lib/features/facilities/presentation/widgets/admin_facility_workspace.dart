import 'package:flutter/material.dart';
import 'package:smartpark/core/utils/date_time_utils.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

Duration facilityMotion(BuildContext context) =>
    MediaQuery.disableAnimationsOf(context)
    ? Duration.zero
    : const Duration(milliseconds: 200);

String facilityWords(Object? value) {
  final text = '${value ?? ''}'.trim();
  return switch (text) {
    '' => 'Not set',
    'ev' => 'EV',
    'vip' => 'VIP',
    _ => DateTimeUtils.words(text),
  };
}

String facilityText(Object? value, [String fallback = 'Not set']) {
  final text = '${value ?? ''}'.trim();
  return text.isEmpty ? fallback : text;
}

String facilityTimeInput(Object? value) {
  final text = '${value ?? ''}'.trim();
  return RegExp(r'^\d{2}:\d{2}').stringMatch(text) ?? text;
}

String facilityNameOf(
  Iterable<Map<String, dynamic>> rows,
  Object? id,
  String fallback,
) {
  for (final row in rows) {
    if (row['id'] == id) return facilityText(row['name'], fallback);
  }
  return fallback;
}

class AdminFacilityWorkspace extends StatelessWidget {
  const AdminFacilityWorkspace({
    required this.title,
    required this.eyebrow,
    required this.description,
    required this.icon,
    required this.body,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String eyebrow;
  final String description;
  final IconData icon;
  final Widget body;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: Text(title, overflow: TextOverflow.ellipsis),
      ),
      body: SafeArea(
        top: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final gap = constraints.maxWidth < 600 ? 16.0 : 28.0;
            return ListView(
              padding: EdgeInsets.fromLTRB(gap, gap, gap, gap + 16),
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1120),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [colors.surface, colors.primaryContainer],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            border: Border.all(color: colors.outlineVariant),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(gap),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    _FacilityIcon(icon: icon, strong: true),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Text(
                                        eyebrow.toUpperCase(),
                                        style: theme.textTheme.labelLarge
                                            ?.copyWith(
                                              color: colors.onPrimaryContainer,
                                              fontWeight: FontWeight.w800,
                                              letterSpacing: 1.15,
                                            ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  title,
                                  style:
                                      (constraints.maxWidth < 600
                                              ? theme.textTheme.headlineSmall
                                              : theme.textTheme.headlineMedium)
                                          ?.copyWith(
                                            color: colors.onSurface,
                                            fontWeight: FontWeight.w800,
                                          ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  description,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: colors.onSurfaceVariant,
                                    height: 1.4,
                                  ),
                                ),
                                if (actions.isNotEmpty) ...[
                                  const SizedBox(height: 16),
                                  Wrap(
                                    spacing: 10,
                                    runSpacing: 8,
                                    children: actions,
                                  ),
                                ],
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        body,
                      ],
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// Keep fields or panels side by side only when each has enough room.
class AdminFacilityGrid extends StatelessWidget {
  const AdminFacilityGrid({
    required this.children,
    this.minWidth = 250,
    this.maxColumns = 2,
    super.key,
  });

  final List<Widget> children;
  final double minWidth;
  final int maxColumns;

  @override
  Widget build(BuildContext context) {
    if (children.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 14.0;
        final width = constraints.maxWidth;
        final columns = ((width + gap) / (minWidth + gap)).floor().clamp(
          1,
          maxColumns,
        );
        final itemWidth = (width - (columns - 1) * gap) / columns;
        return Wrap(
          spacing: gap,
          runSpacing: gap,
          children: [
            for (final child in children)
              SizedBox(
                key: child.key is LocalKey ? child.key : null,
                width: itemWidth,
                child: child,
              ),
          ],
        );
      },
    );
  }
}

class AdminFacilityPanel extends StatelessWidget {
  const AdminFacilityPanel({
    required this.title,
    required this.icon,
    required this.child,
    this.description,
    super.key,
  });

  final String title;
  final IconData icon;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Material(
      color: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colors.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                _FacilityIcon(icon: icon),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (description != null)
                        Text(
                          description!,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            child,
          ],
        ),
      ),
    );
  }
}

class _FacilityIcon extends StatelessWidget {
  const _FacilityIcon({required this.icon, this.strong = false});

  final IconData icon;
  final bool strong;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: strong ? colors.primary : colors.secondaryContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Icon(
          icon,
          size: 20,
          color: strong ? colors.onPrimary : colors.onSecondaryContainer,
        ),
      ),
    );
  }
}

enum FacilityTone { neutral, positive, attention, error }

(Color, Color) _tone(ColorScheme colors, FacilityTone tone) => switch (tone) {
  FacilityTone.neutral => (
    colors.surfaceContainerHigh,
    colors.onSurfaceVariant,
  ),
  FacilityTone.positive => (
    colors.secondaryContainer,
    colors.onSecondaryContainer,
  ),
  FacilityTone.attention => (
    colors.tertiaryContainer,
    colors.onTertiaryContainer,
  ),
  FacilityTone.error => (colors.errorContainer, colors.onErrorContainer),
};

class AdminFacilityTag extends StatelessWidget {
  const AdminFacilityTag(
    this.label, {
    this.tone = FacilityTone.neutral,
    this.icon,
    super.key,
  });

  final String label;
  final FacilityTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = _tone(theme.colorScheme, tone);
    return AnimatedContainer(
      duration: facilityMotion(context),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 15, color: foreground),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              style: theme.textTheme.labelMedium?.copyWith(
                color: foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class AdminFacilityEntry extends StatelessWidget {
  const AdminFacilityEntry({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
    this.selected = false,
    this.edit = false,
    super.key,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final bool selected;
  final bool edit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final radius = BorderRadius.circular(12);
    return AnimatedContainer(
      duration: facilityMotion(context),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: selected
            ? colors.secondaryContainer
            : colors.surfaceContainerLow,
        borderRadius: radius,
        border: Border.all(
          color: selected ? colors.secondary : colors.outlineVariant,
        ),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: Semantics(
          selected: selected,
          child: ListTile(
            shape: RoundedRectangleBorder(borderRadius: radius),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 4,
            ),
            leading: Icon(icon, color: colors.secondary),
            title: Text(
              title,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.w800,
              ),
            ),
            subtitle: Text(subtitle),
            trailing: Icon(
              edit ? Icons.edit_outlined : Icons.chevron_right_rounded,
              size: 20,
            ),
            onTap: onTap,
          ),
        ),
      ),
    );
  }
}

class AdminFacilityNotice extends StatelessWidget {
  const AdminFacilityNotice({
    required this.message,
    this.tone = FacilityTone.neutral,
    this.icon = Icons.info_outline,
    super.key,
  });

  final String? message;
  final FacilityTone tone;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final (background, foreground) = _tone(theme.colorScheme, tone);
    final text = message;
    return Semantics(
      liveRegion: true,
      child: AnimatedSize(
        duration: facilityMotion(context),
        alignment: Alignment.topCenter,
        curve: Curves.easeOut,
        child: text == null
            ? const SizedBox(width: double.infinity)
            : Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: background,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(icon, size: 20, color: foreground),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        text,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: foreground,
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

class AdminFacilityLoading extends StatelessWidget {
  const AdminFacilityLoading(this.label, {super.key});

  final String label;

  @override
  Widget build(BuildContext context) =>
      AdminFacilityNotice(message: label, icon: Icons.hourglass_top_rounded);
}

class AdminFacilitySubmit extends StatelessWidget {
  const AdminFacilitySubmit({
    required this.label,
    required this.onPressed,
    this.saving = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool saving;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilledButton(
        onPressed: saving ? null : onPressed,
        child: AnimatedSize(
          duration: facilityMotion(context),
          curve: Curves.easeOut,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                saving ? Icons.hourglass_top_rounded : Icons.check_rounded,
                size: 18,
              ),
              const SizedBox(width: 8),
              Flexible(child: Text(saving ? 'Saving…' : label)),
            ],
          ),
        ),
      ),
    );
  }
}

class AdminFacilityChoice extends StatelessWidget {
  const AdminFacilityChoice({
    required this.label,
    required this.value,
    required this.options,
    required this.onChanged,
    this.hint,
    super.key,
  });

  final String label;
  final String? value;
  final Map<String, String> options;
  final ValueChanged<String?> onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<String>(
      initialValue: options.containsKey(value) ? value : null,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: hint,
        helperMaxLines: 3,
      ),
      items: [
        for (final entry in options.entries)
          DropdownMenuItem(
            value: entry.key,
            child: Text(entry.value, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: options.isEmpty ? null : onChanged,
    );
  }
}
