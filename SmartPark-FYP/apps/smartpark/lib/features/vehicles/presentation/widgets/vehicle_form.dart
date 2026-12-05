import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/shared/widgets/motion/motion_kit.dart';

class VehicleForm extends StatefulWidget {
  const VehicleForm({
    required this.onSubmit,
    this.plateNumber = '',
    this.make = '',
    this.modelName = '',
    this.color = '',
    this.nickname = '',
    this.isDefault = false,
    this.type = VehicleType.car,
    this.submitLabel = 'Save vehicle',
    super.key,
  });

  final String plateNumber;
  final String make;
  final String modelName;
  final String color;
  final String nickname;
  final bool isDefault;
  final VehicleType type;
  final String submitLabel;
  final Future<void> Function({
    required String plateNumber,
    required String make,
    required String modelName,
    required String color,
    required String nickname,
    required bool isDefault,
    required VehicleType type,
  })
  onSubmit;

  @override
  State<VehicleForm> createState() => _VehicleFormState();
}

class _VehicleFormState extends State<VehicleForm> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _plate;
  late final TextEditingController _make;
  late final TextEditingController _model;
  late final TextEditingController _color;
  late final TextEditingController _nickname;
  late VehicleType _type;
  late bool _default;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _plate = TextEditingController(text: widget.plateNumber);
    _make = TextEditingController(text: widget.make);
    _model = TextEditingController(text: widget.modelName);
    _color = TextEditingController(text: widget.color);
    _nickname = TextEditingController(text: widget.nickname);
    _type = widget.type;
    _default = widget.isDefault;
    _plate.addListener(() {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _plate.dispose();
    _make.dispose();
    _model.dispose();
    _color.dispose();
    _nickname.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_saving || _formKey.currentState?.validate() != true) return;
    setState(() => _saving = true);
    try {
      await widget.onSubmit(
        plateNumber: _plate.text.trim(),
        make: _make.text.trim(),
        modelName: _model.text.trim(),
        color: _color.text.trim(),
        nickname: _nickname.text.trim(),
        isDefault: _default,
        type: _type,
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final plate = _plate.text.trim().toUpperCase();
    var index = 0;
    Widget step(Widget child) =>
        StaggeredEntrance(index: index++, child: child);
    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 620),
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              step(
                HeroBanner(
                  eyebrow: 'Live plate preview',
                  title: plate.isEmpty ? 'Your plate' : plate,
                  subtitle:
                      'Shown on gate passes and checked by the operator at entry.',
                  icon: _iconFor(_type),
                  footer: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 200),
                    child: Container(
                      key: ValueKey(plate),
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFFBEA),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        plate.isEmpty ? 'ABC-123' : plate,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 4,
                          color: plate.isEmpty
                              ? const Color(0xFFB8B8B8)
                              : const Color(0xFF111827),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              step(
                SectionCard(
                  title: 'Vehicle type',
                  icon: Icons.category_outlined,
                  child: Row(
                    children: [
                      for (final type in const [
                        VehicleType.car,
                        VehicleType.motorcycle,
                        VehicleType.ev,
                      ]) ...[
                        Expanded(
                          child: _TypeButton(
                            label: _labelFor(type),
                            icon: _iconFor(type),
                            selected: _type == type,
                            onTap: _saving
                                ? null
                                : () => setState(() => _type = type),
                          ),
                        ),
                        if (type != VehicleType.ev) const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              step(
                SectionCard(
                  title: 'Details',
                  icon: Icons.badge_outlined,
                  child: Column(
                    children: [
                      AppTextField(
                        label: 'Registration number',
                        controller: _plate,
                        icon: Icons.pin_outlined,
                        validator: (value) {
                          final text = value?.trim() ?? '';
                          if (text.isEmpty) {
                            return 'Enter the registration number.';
                          }
                          if (text.length < 3) {
                            return 'That plate looks too short.';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Row(
                        children: [
                          Expanded(
                            child: AppTextField(
                              label: 'Make',
                              controller: _make,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Expanded(
                            child: AppTextField(
                              label: 'Model',
                              controller: _model,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Color',
                        controller: _color,
                        icon: Icons.palette_outlined,
                      ),
                      const SizedBox(height: AppSpacing.md),
                      AppTextField(
                        label: 'Nickname (optional)',
                        controller: _nickname,
                        icon: Icons.label_outline,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              step(
                SectionCard(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  child: SwitchListTile(
                    secondary: const Icon(
                      Icons.star_outline_rounded,
                      color: AppColors.secondary,
                    ),
                    title: const Text(
                      'Default vehicle',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text('Picked first when you reserve'),
                    value: _default,
                    onChanged: _saving
                        ? null
                        : (value) => setState(() => _default = value),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              step(
                PressableScale(
                  onTap: _saving ? null : _submit,
                  child: PrimaryButton(
                    label: _saving ? 'Saving…' : widget.submitLabel,
                    icon: Icons.check_rounded,
                    isLoading: _saving,
                    onPressed: _submit,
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

String _labelFor(VehicleType type) => switch (type) {
  VehicleType.motorcycle => 'Motorcycle',
  VehicleType.ev => 'Electric',
  _ => 'Car',
};

IconData _iconFor(VehicleType type) => switch (type) {
  VehicleType.motorcycle => Icons.two_wheeler,
  VehicleType.ev => Icons.electric_car,
  _ => Icons.directions_car_filled,
};

class _TypeButton extends StatelessWidget {
  const _TypeButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return PressableScale(
      onTap: onTap,
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOut,
          height: 84,
          decoration: BoxDecoration(
            color: selected ? AppColors.primary : AppColors.surfaceLow,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: selected ? AppColors.accent : AppColors.border,
              width: selected ? 2 : 1,
            ),
            boxShadow: selected
                ? const [
                    BoxShadow(
                      color: Color(0x33021625),
                      blurRadius: 14,
                      offset: Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Semantics(
            button: true,
            selected: selected,
            label: label,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AnimatedScale(
                  scale: selected ? 1.15 : 1,
                  duration: const Duration(milliseconds: 220),
                  child: Icon(
                    icon,
                    color: selected
                        ? AppColors.secondaryContainer
                        : AppColors.primary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: selected ? Colors.white : AppColors.primaryText,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
