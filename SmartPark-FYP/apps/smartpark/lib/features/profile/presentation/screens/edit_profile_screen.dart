import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/supabase/supabase_gateway.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final TextEditingController _name;
  String? _message;

  @override
  void initState() {
    super.initState();
    final current = ref.read(authSessionControllerProvider).session?.fullName ?? '';
    _name = TextEditingController(text: current);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    try {
      final userId = SupabaseGateway.requireClient().auth.currentUser?.id;
      if (userId == null) {
        setState(() => _message = 'Sign in to continue.');
        return;
      }
      await SupabaseGateway.guard(() async {
        await SupabaseGateway.requireClient()
            .from('profiles')
            .update({'full_name': _name.text.trim()})
            .eq('id', userId);
      });
      await ref.read(authSessionControllerProvider.notifier).restore();
      setState(() => _message = 'Name saved.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Edit profile')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          TextField(
            controller: _name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),
          const SizedBox(height: AppSpacing.md),
          const Text('Role and account status cannot be changed here.'),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: 'Save', onPressed: _save),
          if (_message != null) Text(_message!),
        ],
      ),
    );
  }
}
