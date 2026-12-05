import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/widgets/auth_workspace.dart';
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
    if (ref.read(authSessionControllerProvider).isLoading ||
        _formKey.currentState?.validate() != true) {
      return;
    }
    if (!_accepted) {
      setState(
        () => _localMessage =
            'Accept the demonstration notice before creating the account.',
      );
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
    return AuthWorkspace(
      title: 'Create an account',
      description:
          'Register as a driver. Your password must have at least 8 characters.',
      eyebrow: 'DRIVER REGISTRATION',
      icon: Icons.person_add_alt_1_outlined,
      formKey: _formKey,
      fields: [
        AppTextField(
          label: 'Full name',
          controller: _name,
          icon: Icons.person_outline,
          autofillHints: const [AutofillHints.name],
          validator: (value) =>
              value == null || value.trim().isEmpty ? 'Enter your name' : null,
        ),
        const SizedBox(height: AppSpacing.md),
        AppTextField(
          label: 'Email',
          controller: _email,
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          validator: Validators.email,
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _password,
          autofillHints: const [AutofillHints.newPassword],
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          label: 'Confirm password',
          controller: _confirm,
          autofillHints: const [AutofillHints.newPassword],
          validator: (value) =>
              value == _password.text ? null : 'Passwords do not match.',
          onSubmitted: (_) => _submit(),
        ),
        const SizedBox(height: AppSpacing.sm),
        CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          controlAffinity: ListTileControlAffinity.leading,
          value: _accepted,
          onChanged: auth.isLoading
              ? null
              : (value) => setState(() {
                  _accepted = value ?? false;
                  _localMessage = null;
                }),
          title: Text(
            'I understand that this demo does not process real payments.',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
        AuthFeedback(message: message),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: auth.isLoading ? 'Creating account…' : 'Create driver account',
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        TextButton(
          onPressed: auth.isLoading ? null : () => context.go(RoutePaths.login),
          child: const Text('Already registered? Sign in'),
        ),
      ],
    );
  }
}
