import 'package:flutter/material.dart';
import 'package:smartpark/features/facilities/presentation/widgets/admin_facility_workspace.dart';

class AdminFacilityFields extends StatelessWidget {
  const AdminFacilityFields({
    required this.name,
    required this.address,
    required this.timezone,
    required this.opens,
    required this.closes,
    required this.status,
    required this.onStatusChanged,
    super.key,
  });

  final TextEditingController name, address, timezone, opens, closes;
  final String status;
  final ValueChanged<String?> onStatusChanged;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      AdminFacilityGrid(
        minWidth: 350,
        children: [
          AdminFacilityPanel(
            title: 'Facility profile',
            icon: Icons.apartment_outlined,
            child: Column(
              children: [
                TextField(
                  controller: name,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                    labelText: 'Name',
                    hintText: 'e.g. SmartPark Central',
                  ),
                ),
                const SizedBox(height: 14),
                TextField(
                  controller: address,
                  keyboardType: TextInputType.streetAddress,
                  decoration: const InputDecoration(labelText: 'Address'),
                ),
                const SizedBox(height: 14),
                AdminFacilityChoice(
                  label: 'Status',
                  value: status,
                  options: {
                    'active': 'Active',
                    'disabled': 'Disabled',
                    if (status != 'active' && status != 'disabled')
                      status: facilityWords(status),
                  },
                  onChanged: onStatusChanged,
                ),
                const SizedBox(height: 10),
                AdminFacilityNotice(
                  message: status == 'disabled'
                      ? 'Disabled facilities cannot take new reservations.'
                      : null,
                  tone: FacilityTone.attention,
                  icon: Icons.event_busy_outlined,
                ),
              ],
            ),
          ),
          AdminFacilityPanel(
            title: 'Operating hours',
            icon: Icons.schedule_rounded,
            description: 'Enter times in local 24-hour format (HH:MM).',
            child: Column(
              children: [
                TextField(
                  controller: timezone,
                  autocorrect: false,
                  decoration: const InputDecoration(
                    labelText: 'Timezone',
                    hintText: 'e.g. Asia/Karachi',
                  ),
                ),
                const SizedBox(height: 14),
                AdminFacilityGrid(
                  minWidth: 130,
                  children: [
                    TextField(
                      controller: opens,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Opens',
                        hintText: '08:00',
                      ),
                    ),
                    TextField(
                      controller: closes,
                      keyboardType: TextInputType.datetime,
                      decoration: const InputDecoration(
                        labelText: 'Closes',
                        hintText: '22:00',
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    ],
  );
}
