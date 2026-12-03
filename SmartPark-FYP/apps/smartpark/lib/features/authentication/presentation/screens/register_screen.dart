import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/widgets/auth_header.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/core/utils/validators.dart';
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
  final _confirm = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  var _accepted = false;
  String? _localMessage;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() == false) {
      return;
    }
    if (!_accepted) {
      setState(() => _localMessage = 'Accept the demonstration notice before creating the account.');
      return;
    }
    setState(() => _localMessage = null);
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
    final message = _localMessage ?? auth.errorMessage;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
        key: _formKey,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.zero,
          children: [
            const AuthHeader(
              title: 'Create account',
              subtitle: 'Public registration creates a driver account. Use at least 8 characters.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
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
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PasswordField(controller: _password),
                  const SizedBox(height: AppSpacing.md),
                  PasswordField(
                    label: 'Confirm password',
                    controller: _confirm,
                    validator: (value) => value == _password.text ? null : 'Passwords do not match.',
                  ),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    controlAffinity: ListTileControlAffinity.leading,
                    value: _accepted,
                    onChanged: (value) => setState(() => _accepted = value ?? false),
                    title: const Text('I understand this is a demonstration account and not a payment service.'),
                  ),
                  if (message != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(AppSpacing.md),
                      decoration: BoxDecoration(
                        color: AppColors.errorContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(message, style: const TextStyle(color: AppColors.occupied)),
                    ),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: auth.isLoading ? 'Creating account' : 'Register',
                    onPressed: auth.isLoading ? null : _submit,
                  ),
                  TextButton(
                    onPressed: () => context.go(RoutePaths.login),
                    child: const Text('Already have an account'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      ),
    );
  }
}
