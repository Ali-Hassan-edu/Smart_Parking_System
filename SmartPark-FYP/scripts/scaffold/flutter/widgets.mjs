const material = "import 'package:flutter/material.dart';\n";

function widgetFile(extraImports, body) {
  return material + extraImports + '\n' + body.trim() + '\n';
}

export function widgetFiles() {
  const files = {};

  files['shared/widgets/common/placeholder_screen.dart'] = widgetFile(
    `import 'package:smartpark/core/constants/app_constants.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';
`,
    `class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({
    required this.title,
    required this.feature,
    this.subtitle,
    this.actions = const [],
    super.key,
  });

  final String title;
  final String feature;
  final String? subtitle;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            Text(AppConstants.appName, style: theme.textTheme.labelLarge),
            const SizedBox(height: AppSpacing.sm),
            Text(feature, style: theme.textTheme.titleSmall),
            const SizedBox(height: AppSpacing.xs),
            Text(title, style: theme.textTheme.headlineMedium),
            if (subtitle != null) ...[
              const SizedBox(height: AppSpacing.sm),
              Text(subtitle!, style: theme.textTheme.bodyMedium),
            ],
            const SizedBox(height: AppSpacing.lg),
            const AppCard(
              child: Text(
                'Phase 1 placeholder. The final layout will follow the Google Stitch design for this screen.',
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: AppSpacing.lg),
              ...actions,
            ],
          ],
        ),
      ),
    );
  }
}`,
  );

  files['shared/widgets/common/app_logo.dart'] = widgetFile(
    `import 'package:smartpark/core/constants/app_constants.dart';
`,
    `class AppLogo extends StatelessWidget {
  const AppLogo({this.size = 28, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Text(
      AppConstants.appName,
      style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: size),
    );
  }
}`,
  );

  files['shared/widgets/common/page_header.dart'] = widgetFile(
    '',
    `class PageHeader extends StatelessWidget {
  const PageHeader({required this.title, this.subtitle, super.key});

  final String title;
  final String? subtitle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.headlineMedium),
        if (subtitle != null) Text(subtitle!),
      ],
    );
  }
}`,
  );

  files['shared/widgets/common/section_header.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class SectionHeader extends StatelessWidget {
  const SectionHeader({required this.title, this.trailing, super.key});

  final String title;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.md, bottom: AppSpacing.xs),
      child: Row(
        children: [
          Expanded(
            child: Text(title, style: Theme.of(context).textTheme.titleMedium),
          ),
          ?trailing,
        ],
      ),
    );
  }
}`,
  );

  files['shared/widgets/common/app_divider.dart'] = widgetFile(
    '',
    `class AppDivider extends StatelessWidget {
  const AppDivider({super.key});

  @override
  Widget build(BuildContext context) => const Divider(height: 1);
}`,
  );

  files['shared/widgets/common/user_avatar.dart'] = widgetFile(
    '',
    `class UserAvatar extends StatelessWidget {
  const UserAvatar({required this.label, this.radius = 18, super.key});

  final String label;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final initial = label.isEmpty ? '?' : label.substring(0, 1).toUpperCase();
    return CircleAvatar(radius: radius, child: Text(initial));
  }
}`,
  );

  files['shared/widgets/common/event_timeline.dart'] = widgetFile(
    '',
    `class TimelineEntry {
  const TimelineEntry({required this.title, required this.timestamp});

  final String title;
  final String timestamp;
}

class EventTimeline extends StatelessWidget {
  const EventTimeline({required this.entries, super.key});

  final List<TimelineEntry> entries;

  @override
  Widget build(BuildContext context) {
    if (entries.isEmpty) {
      return const Text('No events yet.');
    }
    return Column(
      children: [
        for (final entry in entries)
          ListTile(title: Text(entry.title), subtitle: Text(entry.timestamp)),
      ],
    );
  }
}`,
  );

  files['shared/widgets/buttons/primary_button.dart'] = widgetFile(
    '',
    `class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.icon(
      onPressed: onPressed,
      icon: icon == null ? const SizedBox.shrink() : Icon(icon, size: 18),
      label: Text(label),
    );
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}`,
  );

  files['shared/widgets/buttons/secondary_button.dart'] = widgetFile(
    '',
    `class SecondaryButton extends StatelessWidget {
  const SecondaryButton({
    required this.label,
    this.onPressed,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton.tonal(
      onPressed: onPressed,
      child: Text(label),
    );
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}`,
  );

  files['shared/widgets/buttons/outline_button.dart'] = widgetFile(
    '',
    `class OutlineButton extends StatelessWidget {
  const OutlineButton({
    required this.label,
    this.onPressed,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = OutlinedButton(onPressed: onPressed, child: Text(label));
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}`,
  );

  files['shared/widgets/buttons/destructive_button.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_colors.dart';
`,
    `class DestructiveButton extends StatelessWidget {
  const DestructiveButton({
    required this.label,
    this.onPressed,
    this.expand = true,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final button = FilledButton(
      style: FilledButton.styleFrom(backgroundColor: AppColors.occupied),
      onPressed: onPressed,
      child: Text(label),
    );
    if (!expand) {
      return button;
    }
    return SizedBox(width: double.infinity, child: button);
  }
}`,
  );

  files['shared/widgets/buttons/loading_button.dart'] = widgetFile(
    `import 'package:smartpark/shared/widgets/feedback/loading_indicator.dart';
`,
    `class LoadingButton extends StatelessWidget {
  const LoadingButton({
    required this.label,
    this.onPressed,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      child: isLoading
          ? const LoadingIndicator(size: 18)
          : Text(label),
    );
  }
}`,
  );

  files['shared/widgets/buttons/app_icon_button.dart'] = widgetFile(
    '',
    `class AppIconButton extends StatelessWidget {
  const AppIconButton({
    required this.icon,
    required this.tooltip,
    this.onPressed,
    super.key,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}`,
  );

  files['shared/widgets/feedback/loading_indicator.dart'] = widgetFile(
    '',
    `class LoadingIndicator extends StatelessWidget {
  const LoadingIndicator({this.size = 24, super.key});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: size,
        height: size,
        child: const CircularProgressIndicator(strokeWidth: 2),
      ),
    );
  }
}`,
  );

  files['shared/widgets/feedback/skeleton_loader.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_dimensions.dart';
`,
    `class SkeletonLoader extends StatelessWidget {
  const SkeletonLoader({this.height = 16, this.width = double.infinity, super.key});

  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(AppDimensions.inputRadius),
      ),
    );
  }
}`,
  );

  files['shared/widgets/feedback/empty_state.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.title,
    required this.message,
    this.action,
    super.key,
  });

  final String title;
  final String message;
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.lg),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: AppSpacing.xs),
            Text(message, textAlign: TextAlign.center),
            if (action != null) ...[
              const SizedBox(height: AppSpacing.md),
              action!,
            ],
          ],
        ),
      ),
    );
  }
}`,
  );

  files['shared/widgets/feedback/error_state.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class ErrorState extends StatelessWidget {
  const ErrorState({required this.message, this.onRetry, super.key});

  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(Icons.error_outline, color: AppColors.occupied),
          const SizedBox(height: AppSpacing.sm),
          Text(message, textAlign: TextAlign.center),
          if (onRetry != null)
            TextButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}`,
  );

  function banner(className, color, icon) {
    return widgetFile(
      `import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
`,
      `class ${className} extends StatelessWidget {
  const ${className}({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ${color}.withValues(alpha: 0.12),
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.sm),
        child: Row(
          children: [
            Icon(${icon}, color: ${color}),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: Text(message)),
          ],
        ),
      ),
    );
  }
}`,
    );
  }

  files['shared/widgets/feedback/offline_banner.dart'] = banner(
    'OfflineBanner',
    'AppColors.offline',
    'Icons.cloud_off_outlined',
  );
  files['shared/widgets/feedback/success_banner.dart'] = banner(
    'SuccessBanner',
    'AppColors.available',
    'Icons.check_circle_outline',
  );
  files['shared/widgets/feedback/warning_banner.dart'] = banner(
    'WarningBanner',
    'AppColors.reserved',
    'Icons.warning_amber_outlined',
  );

  files['shared/widgets/cards/app_card.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class AppCard extends StatelessWidget {
  const AppCard({required this.child, this.onTap, this.padding, super.key});

  final Widget child;
  final VoidCallback? onTap;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final content = Padding(
      padding: padding ?? const EdgeInsets.all(AppSpacing.md),
      child: child,
    );
    return Card(
      child: onTap == null
          ? content
          : InkWell(
              borderRadius: BorderRadius.circular(AppDimensions.cardRadius),
              onTap: onTap,
              child: content,
            ),
    );
  }
}`,
  );

  function infoCard(className, fields) {
    const params = fields
      .map((field) => (field.required ? `required this.${field.name}` : `this.${field.name}`))
      .join(',\n    ');
    const decls = fields
      .map((field) => `final ${field.type} ${field.name};`)
      .join('\n  ');
    const lines = fields
      .map((field) => {
        if (field.type.endsWith('?')) {
          return `if (${field.name} != null) Text(${field.name}!),`;
        }
        return `Text(${field.name}.toString()),`;
      })
      .join('\n            ');
    return widgetFile(
      `import 'package:smartpark/shared/widgets/cards/app_card.dart';
`,
      `class ${className} extends StatelessWidget {
  const ${className}({
    ${params},
    this.onTap,
    super.key,
  });

  ${decls}
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
            ${lines}
        ],
      ),
    );
  }
}`,
    );
  }

  const titleSub = [
    { name: 'title', type: 'String', required: true },
    { name: 'subtitle', type: 'String?', required: false },
  ];
  files['shared/widgets/cards/kpi_card.dart'] = infoCard('KpiCard', [
    { name: 'label', type: 'String', required: true },
    { name: 'value', type: 'String', required: true },
  ]);
  files['shared/widgets/cards/facility_card.dart'] = infoCard('FacilityCard', titleSub);
  files['shared/widgets/cards/parking_slot_card.dart'] = infoCard('ParkingSlotCard', [
    { name: 'code', type: 'String', required: true },
    { name: 'statusLabel', type: 'String', required: true },
  ]);
  files['shared/widgets/cards/booking_card.dart'] = infoCard('BookingCard', titleSub);
  files['shared/widgets/cards/vehicle_card.dart'] = infoCard('VehicleCard', titleSub);
  files['shared/widgets/cards/session_card.dart'] = infoCard('SessionCard', titleSub);
  files['shared/widgets/cards/wallet_card.dart'] = infoCard('WalletCard', [
    { name: 'balanceLabel', type: 'String', required: true },
    { name: 'accountLabel', type: 'String?', required: false },
  ]);
  files['shared/widgets/cards/sensor_card.dart'] = infoCard('SensorCard', titleSub);
  files['shared/widgets/cards/notification_card.dart'] = infoCard('NotificationCard', titleSub);

  files['shared/widgets/status/status_badge.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class StatusBadge extends StatelessWidget {
  const StatusBadge({required this.label, required this.color, super.key});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xxs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
    );
  }
}`,
  );

  files['shared/widgets/status/parking_status_badge.dart'] = widgetFile(
    `import 'package:smartpark/core/enums/occupancy_status.dart';
import 'package:smartpark/core/enums/slot_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';
`,
    `class ParkingStatusBadge extends StatelessWidget {
  const ParkingStatusBadge({
    required this.reservation,
    required this.occupancy,
    this.offline = false,
    super.key,
  });

  final SlotStatus reservation;
  final OccupancyStatus occupancy;
  final bool offline;

  @override
  Widget build(BuildContext context) {
    if (offline) {
      return const StatusBadge(label: 'Offline', color: AppColors.offline);
    }
    if (occupancy == OccupancyStatus.occupied) {
      return const StatusBadge(label: 'Occupied', color: AppColors.occupied);
    }
    if (reservation == SlotStatus.reserved) {
      return const StatusBadge(label: 'Reserved', color: AppColors.reserved);
    }
    return const StatusBadge(label: 'Available', color: AppColors.available);
  }
}`,
  );

  files['shared/widgets/status/booking_status_badge.dart'] = widgetFile(
    `import 'package:smartpark/core/enums/booking_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';
`,
    `class BookingStatusBadge extends StatelessWidget {
  const BookingStatusBadge({required this.status, super.key});

  final BookingStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      BookingStatus.confirmed || BookingStatus.checkedIn => AppColors.available,
      BookingStatus.cancelled || BookingStatus.expired || BookingStatus.noShow => AppColors.occupied,
      BookingStatus.completed => AppColors.secondaryText,
      BookingStatus.pending => AppColors.reserved,
    };
    return StatusBadge(label: status.name, color: color);
  }
}`,
  );

  files['shared/widgets/status/connection_indicator.dart'] = widgetFile(
    `import 'package:smartpark/core/enums/connection_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
`,
    `class ConnectionIndicator extends StatelessWidget {
  const ConnectionIndicator({required this.status, super.key});

  final ConnectionStatus status;

  @override
  Widget build(BuildContext context) {
    final color = switch (status) {
      ConnectionStatus.online => AppColors.available,
      ConnectionStatus.offline => AppColors.offline,
      ConnectionStatus.reconnecting => AppColors.reserved,
    };
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.circle, size: 10, color: color),
        const SizedBox(width: 6),
        Text(status.name),
      ],
    );
  }
}`,
  );

  files['shared/widgets/status/sensor_status_indicator.dart'] = widgetFile(
    `import 'package:smartpark/core/enums/sensor_health_status.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/status/status_badge.dart';
`,
    `class SensorStatusIndicator extends StatelessWidget {
  const SensorStatusIndicator({required this.health, super.key});

  final SensorHealthStatus health;

  @override
  Widget build(BuildContext context) {
    final color = health == SensorHealthStatus.healthy
        ? AppColors.available
        : AppColors.reserved;
    return StatusBadge(label: health.name, color: color);
  }
}`,
  );

  function field(className, extra) {
    return widgetFile(
      '',
      `class ${className} extends StatelessWidget {
  const ${className}({
    required this.label,
    this.controller,
    this.onChanged,
    this.validator,
    super.key,
  });

  final String label;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;
  final FormFieldValidator<String>? validator;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      onChanged: onChanged,
      validator: validator,
      ${extra}
      decoration: InputDecoration(labelText: label),
    );
  }
}`,
    );
  }

  files['shared/widgets/inputs/app_text_field.dart'] = field('AppTextField', '');
  files['shared/widgets/inputs/password_field.dart'] = widgetFile(
    `import 'package:smartpark/core/utils/validators.dart';
`,
    `class PasswordField extends StatefulWidget {
  const PasswordField({this.controller, this.onChanged, super.key});

  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _obscure = true;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      onChanged: widget.onChanged,
      obscureText: _obscure,
      validator: Validators.password,
      decoration: InputDecoration(
        labelText: 'Password',
        suffixIcon: IconButton(
          onPressed: () => setState(() => _obscure = !_obscure),
          icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
        ),
      ),
    );
  }
}`,
  );
  files['shared/widgets/inputs/search_field.dart'] = widgetFile(
    '',
    `class SearchField extends StatelessWidget {
  const SearchField({this.hint = 'Search', this.onChanged, super.key});

  final String hint;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TextField(
      onChanged: onChanged,
      decoration: InputDecoration(
        hintText: hint,
        prefixIcon: const Icon(Icons.search),
      ),
    );
  }
}`,
  );
  files['shared/widgets/inputs/app_dropdown.dart'] = widgetFile(
    '',
    `class AppDropdown<T> extends StatelessWidget {
  const AppDropdown({
    required this.label,
    required this.items,
    required this.itemLabel,
    this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final List<T> items;
  final String Function(T item) itemLabel;
  final T? value;
  final ValueChanged<T?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: value,
      items: [
        for (final item in items)
          DropdownMenuItem<T>(value: item, child: Text(itemLabel(item))),
      ],
      onChanged: onChanged,
      decoration: InputDecoration(labelText: label),
    );
  }
}`,
  );
  files['shared/widgets/inputs/date_input.dart'] = field('DateInput', 'readOnly: true,');
  files['shared/widgets/inputs/time_input.dart'] = field('TimeInput', 'readOnly: true,');
  files['shared/widgets/inputs/numeric_input.dart'] = field(
    'NumericInput',
    'keyboardType: TextInputType.number,',
  );
  files['shared/widgets/inputs/app_checkbox.dart'] = widgetFile(
    '',
    `class AppCheckbox extends StatelessWidget {
  const AppCheckbox({
    required this.label,
    required this.value,
    this.onChanged,
    super.key,
  });

  final String label;
  final bool value;
  final ValueChanged<bool?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return CheckboxListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(label),
      value: value,
      onChanged: onChanged,
    );
  }
}`,
  );
  files['shared/widgets/inputs/filter_chip_group.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_spacing.dart';
`,
    `class FilterChipGroup extends StatelessWidget {
  const FilterChipGroup({
    required this.options,
    required this.selected,
    required this.onSelected,
    super.key,
  });

  final List<String> options;
  final String? selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      children: [
        for (final option in options)
          FilterChip(
            label: Text(option),
            selected: option == selected,
            onSelected: (_) => onSelected(option),
          ),
      ],
    );
  }
}`,
  );

  function dialog(className, confirmLabel) {
    return widgetFile(
      '',
      `class ${className} extends StatelessWidget {
  const ${className}({
    required this.title,
    required this.message,
    super.key,
  });

  final String title;
  final String message;

  static Future<bool> show(
    BuildContext context, {
    required String title,
    required String message,
  }) {
    return showDialog<bool>(
      context: context,
      builder: (context) => ${className}(title: title, message: message),
    ).then((value) => value ?? false);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(title),
      content: Text(message),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(true),
          child: const Text('${confirmLabel}'),
        ),
      ],
    );
  }
}`,
    );
  }

  files['shared/widgets/dialogs/confirmation_dialog.dart'] = dialog('ConfirmationDialog', 'Confirm');
  files['shared/widgets/dialogs/delete_dialog.dart'] = dialog('DeleteDialog', 'Delete');
  files['shared/widgets/dialogs/error_dialog.dart'] = widgetFile(
    '',
    `class ErrorDialog extends StatelessWidget {
  const ErrorDialog({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Something went wrong'),
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}`,
  );
  files['shared/widgets/dialogs/success_dialog.dart'] = widgetFile(
    '',
    `class SuccessDialog extends StatelessWidget {
  const SuccessDialog({required this.message, super.key});

  final String message;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Done'),
      content: Text(message),
      actions: [
        FilledButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Close'),
        ),
      ],
    );
  }
}`,
  );

  files['shared/widgets/charts/app_line_chart.dart'] = widgetFile(
    `import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';
`,
    `class AppLineChart extends StatelessWidget {
  const AppLineChart({this.values = const <double>[], super.key});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A line chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: LineChart(
        LineChartData(
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var index = 0; index < values.length; index++)
                  FlSpot(index.toDouble(), values[index]),
              ],
              color: AppColors.accent,
              barWidth: 2,
              dotData: const FlDotData(show: false),
            ),
          ],
        ),
      ),
    );
  }
}`,
  );

  files['shared/widgets/charts/app_bar_chart.dart'] = widgetFile(
    `import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';
`,
    `class AppBarChart extends StatelessWidget {
  const AppBarChart({this.values = const <double>[], super.key});

  final List<double> values;

  @override
  Widget build(BuildContext context) {
    if (values.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A bar chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: BarChart(
        BarChartData(
          barGroups: [
            for (var index = 0; index < values.length; index++)
              BarChartGroupData(
                x: index,
                barRods: [
                  BarChartRodData(toY: values[index], color: AppColors.accent),
                ],
              ),
          ],
        ),
      ),
    );
  }
}`,
  );

  files['shared/widgets/charts/app_donut_chart.dart'] = widgetFile(
    `import 'package:fl_chart/fl_chart.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';
`,
    `class DonutSlice {
  const DonutSlice({required this.label, required this.value, required this.color});

  final String label;
  final double value;
  final Color color;
}

class AppDonutChart extends StatelessWidget {
  const AppDonutChart({this.slices = const <DonutSlice>[], super.key});

  final List<DonutSlice> slices;

  @override
  Widget build(BuildContext context) {
    if (slices.isEmpty) {
      return const EmptyState(
        title: 'No chart data',
        message: 'A donut chart will appear when analytics data is connected.',
      );
    }
    return SizedBox(
      height: 180,
      child: PieChart(
        PieChartData(
          centerSpaceRadius: 36,
          sections: [
            for (final slice in slices)
              PieChartSectionData(
                value: slice.value,
                color: slice.color,
                title: slice.label,
              ),
          ],
        ),
      ),
    );
  }
}`,
  );

  files['shared/widgets/charts/app_heatmap.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/shared/widgets/feedback/empty_state.dart';
`,
    `class AppHeatmap extends StatelessWidget {
  const AppHeatmap({this.cells = const <double>[], this.columns = 6, super.key});

  final List<double> cells;
  final int columns;

  @override
  Widget build(BuildContext context) {
    if (cells.isEmpty) {
      return const EmptyState(
        title: 'No heatmap data',
        message: 'Occupancy intensity will appear when snapshots are connected.',
      );
    }
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: cells.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: columns,
      ),
      itemBuilder: (context, index) {
        final alpha = (cells[index].clamp(0, 1) * 0.85) + 0.1;
        return ColoredBox(color: AppColors.accent.withValues(alpha: alpha));
      },
    );
  }
}`,
  );

  files['shared/widgets/tables/app_data_table.dart'] = widgetFile(
    '',
    `class AppDataTable extends StatelessWidget {
  const AppDataTable({required this.columns, required this.rows, super.key});

  final List<String> columns;
  final List<List<String>> rows;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: DataTable(
        columns: [
          for (final column in columns) DataColumn(label: Text(column)),
        ],
        rows: [
          for (final row in rows)
            DataRow(
              cells: [for (final cell in row) DataCell(Text(cell))],
            ),
        ],
      ),
    );
  }
}`,
  );

  files['shared/widgets/tables/table_pagination.dart'] = widgetFile(
    '',
    `class TablePagination extends StatelessWidget {
  const TablePagination({
    required this.page,
    required this.pageCount,
    this.onPrevious,
    this.onNext,
    super.key,
  });

  final int page;
  final int pageCount;
  final VoidCallback? onPrevious;
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconButton(onPressed: onPrevious, icon: const Icon(Icons.chevron_left)),
        Text('Page $page of $pageCount'),
        IconButton(onPressed: onNext, icon: const Icon(Icons.chevron_right)),
      ],
    );
  }
}`,
  );

  files['shared/widgets/tables/table_filters.dart'] = widgetFile(
    `import 'package:smartpark/shared/widgets/inputs/search_field.dart';
`,
    `class TableFilters extends StatelessWidget {
  const TableFilters({this.onSearch, super.key});

  final ValueChanged<String>? onSearch;

  @override
  Widget build(BuildContext context) {
    return SearchField(hint: 'Filter rows', onChanged: onSearch);
  }
}`,
  );

  files['shared/widgets/tables/row_action_menu.dart'] = widgetFile(
    '',
    `class RowAction {
  const RowAction({required this.label, required this.onSelected});

  final String label;
  final VoidCallback onSelected;
}

class RowActionMenu extends StatelessWidget {
  const RowActionMenu({required this.actions, super.key});

  final List<RowAction> actions;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<int>(
      onSelected: (index) => actions[index].onSelected(),
      itemBuilder: (context) => [
        for (var index = 0; index < actions.length; index++)
          PopupMenuItem<int>(value: index, child: Text(actions[index].label)),
      ],
    );
  }
}`,
  );

  files['shared/navigation/shell_destination.dart'] = widgetFile(
    '',
    `class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.path,
    required this.icon,
  });

  final String label;
  final String path;
  final IconData icon;
}`,
  );

  files['shared/widgets/navigation/driver_bottom_navigation.dart'] = widgetFile(
    `import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
`,
    `const driverDestinations = <ShellDestination>[
  ShellDestination(
    label: 'Home',
    path: RoutePaths.driverHome,
    icon: Icons.home_outlined,
  ),
  ShellDestination(
    label: 'Parking',
    path: RoutePaths.parkingDiscovery,
    icon: Icons.local_parking_outlined,
  ),
  ShellDestination(
    label: 'Bookings',
    path: RoutePaths.myBookings,
    icon: Icons.event_note_outlined,
  ),
  ShellDestination(
    label: 'Wallet',
    path: RoutePaths.wallet,
    icon: Icons.account_balance_wallet_outlined,
  ),
  ShellDestination(
    label: 'Profile',
    path: RoutePaths.profile,
    icon: Icons.person_outline,
  ),
];

class DriverBottomNavigation extends StatelessWidget {
  const DriverBottomNavigation({super.key});

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    var index = 0;
    for (var destinationIndex = 0; destinationIndex < driverDestinations.length; destinationIndex++) {
      if (location.startsWith(driverDestinations[destinationIndex].path)) {
        index = destinationIndex;
      }
    }
    return NavigationBar(
      selectedIndex: index,
      onDestinationSelected: (selected) {
        context.go(driverDestinations[selected].path);
      },
      destinations: [
        for (final destination in driverDestinations)
          NavigationDestination(
            icon: Icon(destination.icon),
            label: destination.label,
          ),
      ],
    );
  }
}`,
  );

  files['shared/widgets/navigation/app_topbar.dart'] = widgetFile(
    `import 'package:smartpark/shared/widgets/common/app_logo.dart';
`,
    `class AppTopbar extends StatelessWidget {
  const AppTopbar({required this.title, this.onMenu, super.key});

  final String title;
  final VoidCallback? onMenu;

  @override
  Widget build(BuildContext context) {
    return Material(
      child: ListTile(
        leading: onMenu == null
            ? const AppLogo(size: 18)
            : IconButton(onPressed: onMenu, icon: const Icon(Icons.menu)),
        title: Text(title),
      ),
    );
  }
}`,
  );

  function sidebar(className, destinationsConst) {
    return widgetFile(
      `import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
`,
      `${destinationsConst}

class ${className} extends StatelessWidget {
  const ${className}({this.collapsed = false, this.onToggle, super.key});

  final bool collapsed;
  final VoidCallback? onToggle;

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.path;
    final width = collapsed
        ? AppDimensions.sidebarCollapsedWidth
        : AppDimensions.sidebarWidth;
    return SizedBox(
      width: width,
      child: Material(
        child: ListView(
          children: [
            IconButton(
              tooltip: collapsed ? 'Expand' : 'Collapse',
              onPressed: onToggle,
              icon: Icon(collapsed ? Icons.chevron_right : Icons.chevron_left),
            ),
            for (final destination in destinations)
              ListTile(
                selected: location.startsWith(destination.path),
                leading: Icon(destination.icon),
                title: collapsed ? null : Text(destination.label),
                onTap: () => context.go(destination.path),
              ),
          ],
        ),
      ),
    );
  }
}`,
    );
  }

  files['shared/widgets/navigation/admin_sidebar.dart'] = sidebar(
    'AdminSidebar',
    `const destinations = <ShellDestination>[
  ShellDestination(label: 'Dashboard', path: RoutePaths.adminDashboard, icon: Icons.dashboard_outlined),
  ShellDestination(label: 'Live', path: RoutePaths.adminLiveParking, icon: Icons.map_outlined),
  ShellDestination(label: 'Facilities', path: RoutePaths.adminFacilities, icon: Icons.apartment_outlined),
  ShellDestination(label: 'Slots', path: RoutePaths.adminParkingSlots, icon: Icons.grid_view_outlined),
  ShellDestination(label: 'Reservations', path: RoutePaths.adminReservations, icon: Icons.event_available_outlined),
  ShellDestination(label: 'Sessions', path: RoutePaths.adminParkingSessions, icon: Icons.timer_outlined),
  ShellDestination(label: 'Gates', path: RoutePaths.adminGateControl, icon: Icons.sensor_door_outlined),
  ShellDestination(label: 'Simulation', path: RoutePaths.simulationDashboard, icon: Icons.play_circle_outline),
  ShellDestination(label: 'Sensors', path: RoutePaths.adminSensorHealth, icon: Icons.sensors_outlined),
  ShellDestination(label: 'Analytics', path: RoutePaths.adminAnalytics, icon: Icons.insights_outlined),
  ShellDestination(label: 'Users', path: RoutePaths.adminUsers, icon: Icons.group_outlined),
  ShellDestination(label: 'Settings', path: RoutePaths.adminSettings, icon: Icons.settings_outlined),
];`,
  );

  files['shared/widgets/navigation/operator_sidebar.dart'] = sidebar(
    'OperatorSidebar',
    `const destinations = <ShellDestination>[
  ShellDestination(label: 'Dashboard', path: RoutePaths.operatorDashboard, icon: Icons.dashboard_outlined),
  ShellDestination(label: 'Live', path: RoutePaths.operatorLiveParking, icon: Icons.map_outlined),
  ShellDestination(label: 'Arrivals', path: RoutePaths.operatorPendingArrivals, icon: Icons.login),
  ShellDestination(label: 'Sessions', path: RoutePaths.operatorActiveSessions, icon: Icons.timer_outlined),
  ShellDestination(label: 'Gates', path: RoutePaths.operatorGateControl, icon: Icons.sensor_door_outlined),
  ShellDestination(label: 'Simulator', path: RoutePaths.operatorSimulator, icon: Icons.play_circle_outline),
  ShellDestination(label: 'Alerts', path: RoutePaths.operatorSensorAlerts, icon: Icons.notification_important_outlined),
  ShellDestination(label: 'Profile', path: RoutePaths.operatorProfile, icon: Icons.person_outline),
];`,
  );

  files['shared/widgets/navigation/breadcrumb_navigation.dart'] = widgetFile(
    '',
    `class BreadcrumbNavigation extends StatelessWidget {
  const BreadcrumbNavigation({required this.items, super.key});

  final List<String> items;

  @override
  Widget build(BuildContext context) {
    return Text(items.join(' / '));
  }
}`,
  );

  files['shared/widgets/navigation/mobile_drawer.dart'] = widgetFile(
    `import 'package:go_router/go_router.dart';
import 'package:smartpark/shared/navigation/shell_destination.dart';
`,
    `class MobileDrawer extends StatelessWidget {
  const MobileDrawer({required this.items, super.key});

  final List<ShellDestination> items;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: ListView(
        children: [
          for (final item in items)
            ListTile(
              leading: Icon(item.icon),
              title: Text(item.label),
              onTap: () {
                Navigator.of(context).pop();
                context.go(item.path);
              },
            ),
        ],
      ),
    );
  }
}`,
  );

  files['shared/layouts/responsive_layout.dart'] = widgetFile(
    `import 'package:smartpark/core/utils/responsive_utils.dart';
import 'package:smartpark/shared/layouts/desktop_layout.dart';
import 'package:smartpark/shared/layouts/mobile_layout.dart';
import 'package:smartpark/shared/layouts/tablet_layout.dart';
`,
    `class ResponsiveLayout extends StatelessWidget {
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
}`,
  );

  for (const [file, className] of [
    ['desktop_layout.dart', 'DesktopLayout'],
    ['tablet_layout.dart', 'TabletLayout'],
    ['mobile_layout.dart', 'MobileLayout'],
  ]) {
    files['shared/layouts/' + file] = widgetFile(
      '',
      `class ${className} extends StatelessWidget {
  const ${className}({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}`,
    );
  }

  files['shared/layouts/driver_shell.dart'] = widgetFile(
    `import 'package:smartpark/shared/widgets/navigation/driver_bottom_navigation.dart';
`,
    `class DriverShell extends StatelessWidget {
  const DriverShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 800;
    return Scaffold(
      body: child,
      bottomNavigationBar: wide ? null : const DriverBottomNavigation(),
    );
  }
}`,
  );

  files['shared/layouts/admin_shell.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/widgets/navigation/admin_sidebar.dart';
import 'package:smartpark/shared/widgets/navigation/app_topbar.dart';
import 'package:smartpark/shared/widgets/navigation/mobile_drawer.dart';
`,
    `class AdminShell extends StatefulWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    return Scaffold(
      key: _scaffoldKey,
      drawer: wide ? null : const MobileDrawer(items: destinations),
      body: Row(
        children: [
          if (wide)
            AdminSidebar(
              collapsed: _collapsed,
              onToggle: () => setState(() => _collapsed = !_collapsed),
            ),
          Expanded(
            child: Column(
              children: [
                AppTopbar(
                  title: 'Administration',
                  onMenu: wide ? null : () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}`,
  );

  files['shared/layouts/operator_shell.dart'] = widgetFile(
    `import 'package:smartpark/core/theme/app_dimensions.dart';
import 'package:smartpark/shared/widgets/navigation/app_topbar.dart';
import 'package:smartpark/shared/widgets/navigation/mobile_drawer.dart';
import 'package:smartpark/shared/widgets/navigation/operator_sidebar.dart';
`,
    `class OperatorShell extends StatefulWidget {
  const OperatorShell({required this.child, super.key});

  final Widget child;

  @override
  State<OperatorShell> createState() => _OperatorShellState();
}

class _OperatorShellState extends State<OperatorShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();
  bool _collapsed = false;

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= AppDimensions.tabletBreakpoint;
    return Scaffold(
      key: _scaffoldKey,
      drawer: wide ? null : const MobileDrawer(items: destinations),
      body: Row(
        children: [
          if (wide)
            OperatorSidebar(
              collapsed: _collapsed,
              onToggle: () => setState(() => _collapsed = !_collapsed),
            ),
          Expanded(
            child: Column(
              children: [
                AppTopbar(
                  title: 'Operator',
                  onMenu: wide ? null : () => _scaffoldKey.currentState?.openDrawer(),
                ),
                Expanded(child: widget.child),
              ],
            ),
          ),
        ],
      ),
    );
  }
}`,
  );

  files['shared/models/pagination_model.dart'] = `class PaginationModel {
  const PaginationModel({
    required this.page,
    required this.pageSize,
    required this.total,
  });

  final int page;
  final int pageSize;
  final int total;

  int get pageCount {
    if (pageSize <= 0) {
      return 1;
    }
    final pages = (total / pageSize).ceil();
    return pages == 0 ? 1 : pages;
  }
}
`;

  files['shared/models/filter_model.dart'] = `class FilterModel {
  const FilterModel({this.query = '', this.status});

  final String query;
  final String? status;
}
`;

  files['shared/models/date_range_model.dart'] = `class DateRangeModel {
  const DateRangeModel({required this.start, required this.end});

  final DateTime start;
  final DateTime end;

  bool contains(DateTime value) {
    final utc = value.toUtc();
    return !utc.isBefore(start.toUtc()) && !utc.isAfter(end.toUtc());
  }
}
`;

  return files;
}
