import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';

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
    super.key,
  });

  final String plateNumber;
  final String make;
  final String modelName;
  final String color;
  final String nickname;
  final bool isDefault;
  final VehicleType type;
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
      if (mounted) {
        setState(() {});
      }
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

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('LIVE PLATE PREVIEW', style: TextStyle(fontSize: 11, color: AppColors.secondaryText)),
                    Text('Shown on your reservations'),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Flexible(
                child: Text(
                  _plate.text.isEmpty ? 'PLATE' : _plate.text.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.2),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.md),
        const Text('Vehicle type', style: TextStyle(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppSpacing.sm),
        Wrap(
          spacing: AppSpacing.sm,
          runSpacing: AppSpacing.sm,
          children: [
            for (final type in const [VehicleType.car, VehicleType.motorcycle, VehicleType.ev])
              _TypeButton(
                label: type.name,
                icon: type == VehicleType.motorcycle ? Icons.two_wheeler : Icons.directions_car_outlined,
                selected: _type == type,
                onTap: () => setState(() => _type = type),
              ),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Registration number', controller: _plate),
        const SizedBox(height: AppSpacing.md),
        Row(
          children: [
            Expanded(child: AppTextField(label: 'Make', controller: _make)),
            const SizedBox(width: AppSpacing.sm),
            Expanded(child: AppTextField(label: 'Model', controller: _model)),
          ],
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Color', controller: _color),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Nickname', controller: _nickname),
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text('Use as the default vehicle'),
          value: _default,
          onChanged: (value) => setState(() => _default = value),
        ),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: _saving ? 'Saving' : 'Save vehicle',
          icon: Icons.add,
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  await widget.onSubmit(
                    plateNumber: _plate.text.trim(),
                    make: _make.text.trim(),
                    modelName: _model.text.trim(),
                    color: _color.text.trim(),
                    nickname: _nickname.text.trim(),
                    isDefault: _default,
                    type: _type,
                  );
                  if (mounted) {
                    setState(() => _saving = false);
                  }
                },
        ),
      ],
    );
  }
}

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
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: selected ? AppColors.secondaryContainer : AppColors.surfaceLow,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: SizedBox(
          width: 108,
          height: 72,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: AppColors.primary),
              Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
            ],
          ),
        ),
      ),
    );
  }
}
