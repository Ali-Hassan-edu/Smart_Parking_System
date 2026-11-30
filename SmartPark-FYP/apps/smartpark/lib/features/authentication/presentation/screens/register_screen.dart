import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/shared/widgets/inputs/password_field.dart';

class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() == false) {
      return;
    }
    final created = await ref
        .read(authSessionControllerProvider.notifier)
        .register(
          LoginCredentials(
            email: _email.text.trim(),
            password: _password.text,
            fullName: _name.text.trim(),
          ),
        );
    if (created && mounted) {
      context.go(RoutePaths.driverHome);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionControllerProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Create account')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
            const Text('Public registration creates a driver account.'),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Full name',
              controller: _name,
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Enter your name'
                  : null,
            ),
            const SizedBox(height: AppSpacing.md),
            AppTextField(
              label: 'Email',
              controller: _email,
              validator: (value) => value != null && value.contains('@')
                  ? null
                  : 'Enter an email',
            ),
            const SizedBox(height: AppSpacing.md),
            PasswordField(controller: _password),
            if (auth.errorMessage != null) ...[
              const SizedBox(height: AppSpacing.md),
              Text(auth.errorMessage!),
            ],
            const SizedBox(height: AppSpacing.lg),
            PrimaryButton(
              label: auth.isLoading ? 'Creating account' : 'Register',
              onPressed: auth.isLoading ? null : _submit,
            ),
          ],
        ),
      ),
    );
  }
}
