import 'package:flutter/material.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class StaffEditor extends StatelessWidget {
  const StaffEditor({
    required this.title,
    required this.children,
    required this.onSave,
    this.saving = false,
    this.message,
    this.saveLabel = 'Save',
    super.key,
  });

  final String title;
  final List<Widget> children;
  final VoidCallback? onSave;
  final bool saving;
  final String? message;
  final String saveLabel;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: Text(title)),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          Container(
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: AppColors.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (final child in children) ...[
                  child,
                  const SizedBox(height: AppSpacing.sm),
                ],
                if (message != null)
                  Text(
                    message!,
                    style: TextStyle(
                      color: message!.toLowerCase().contains('saved') || message!.toLowerCase().contains('authorized')
                          ? AppColors.available
                          : AppColors.occupied,
                    ),
                  ),
                const SizedBox(height: AppSpacing.sm),
                PrimaryButton(
                  label: saving ? 'Saving' : saveLabel,
                  onPressed: saving ? null : onSave,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
