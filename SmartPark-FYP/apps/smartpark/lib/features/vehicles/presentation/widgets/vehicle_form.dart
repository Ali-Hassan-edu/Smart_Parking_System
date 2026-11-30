import 'package:flutter/material.dart';
import 'package:smartpark/core/enums/vehicle_type.dart';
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
    this.type = VehicleType.car,
    super.key,
  });

  final String plateNumber;
  final String make;
  final String modelName;
  final String color;
  final VehicleType type;
  final Future<void> Function({
    required String plateNumber,
    required String make,
    required String modelName,
    required String color,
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
  late VehicleType _type;
  var _saving = false;

  @override
  void initState() {
    super.initState();
    _plate = TextEditingController(text: widget.plateNumber);
    _make = TextEditingController(text: widget.make);
    _model = TextEditingController(text: widget.modelName);
    _color = TextEditingController(text: widget.color);
    _type = widget.type;
  }

  @override
  void dispose() {
    _plate.dispose();
    _make.dispose();
    _model.dispose();
    _color.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: [
        AppTextField(label: 'Registration number', controller: _plate),
        const SizedBox(height: AppSpacing.md),
        DropdownButtonFormField<VehicleType>(
          initialValue: _type,
          decoration: const InputDecoration(labelText: 'Type'),
          items: const [
            DropdownMenuItem(value: VehicleType.car, child: Text('Car')),
            DropdownMenuItem(
              value: VehicleType.motorcycle,
              child: Text('Motorcycle'),
            ),
            DropdownMenuItem(value: VehicleType.ev, child: Text('EV')),
          ],
          onChanged: (value) => setState(() => _type = value ?? _type),
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Make', controller: _make),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Model', controller: _model),
        const SizedBox(height: AppSpacing.md),
        AppTextField(label: 'Color', controller: _color),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: _saving ? 'Saving' : 'Save vehicle',
          onPressed: _saving
              ? null
              : () async {
                  setState(() => _saving = true);
                  await widget.onSubmit(
                    plateNumber: _plate.text.trim(),
                    make: _make.text.trim(),
                    modelName: _model.text.trim(),
                    color: _color.text.trim(),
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
