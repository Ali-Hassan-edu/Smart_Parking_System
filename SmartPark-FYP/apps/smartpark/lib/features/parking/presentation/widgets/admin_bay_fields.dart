import 'package:flutter/material.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminBayFields extends StatelessWidget {
  const AdminBayFields({
    required this.code,
    required this.width,
    required this.length,
    required this.device,
    required this.type,
    required this.availability,
    required this.onTypeChanged,
    required this.onAvailabilityChanged,
    super.key,
  });

  final TextEditingController code, width, length, device;
  final String type, availability;
  final ValueChanged<String?> onTypeChanged, onAvailabilityChanged;

  @override
  Widget build(BuildContext context) {
    return AdminFacilityGrid(
      minWidth: 350,
      children: [
        AdminFacilityPanel(
          title: 'Bay specifications',
          icon: Icons.local_parking_rounded,
          child: Column(
            children: [
              TextField(
                controller: code,
                decoration: const InputDecoration(
                  labelText: 'Bay code',
                  hintText: 'e.g. A-01',
                ),
              ),
              const SizedBox(height: 14),
              AdminFacilityChoice(
                label: 'Bay type',
                value: type,
                options: {
                  'car': 'Car',
                  'motorcycle': 'Motorcycle',
                  'ev': 'EV',
                  if (!const ['car', 'motorcycle', 'ev'].contains(type))
                    type: facilityWords(type),
                },
                onChanged: onTypeChanged,
              ),
              const SizedBox(height: 14),
              AdminFacilityGrid(
                minWidth: 120,
                children: [
                  TextField(
                    controller: width,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Width',
                      suffixText: 'cm',
                    ),
                  ),
                  TextField(
                    controller: length,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Length',
                      suffixText: 'cm',
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        AdminFacilityPanel(
          title: 'Operations & sensor',
          icon: Icons.sensors_outlined,
          child: Column(
            children: [
              AdminFacilityChoice(
                label: 'Operational availability',
                value: availability,
                options: {
                  'available': 'Available',
                  'out_of_service': 'Out of service',
                  if (availability != 'available' &&
                      availability != 'out_of_service')
                    availability: facilityWords(availability),
                },
                onChanged: onAvailabilityChanged,
              ),
              const SizedBox(height: 14),
              TextField(
                controller: device,
                autocorrect: false,
                decoration: const InputDecoration(
                  labelText: 'Virtual sensor device ID',
                  helperText: 'Optional',
                  helperMaxLines: 2,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
