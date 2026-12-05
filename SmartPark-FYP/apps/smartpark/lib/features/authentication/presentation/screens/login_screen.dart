import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/widgets/auth_workspace.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/core/utils/validators.dart';
import 'package:smartpark/shared/widgets/inputs/password_field.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (ref.read(authSessionControllerProvider).isLoading ||
        _formKey.currentState?.validate() != true) {
      return;
    }
    final signedIn = await ref
        .read(authSessionControllerProvider.notifier)
        .login(
          LoginCredentials(email: _email.text.trim(), password: _password.text),
        );
    if (!signedIn || !mounted) {
      return;
    }
    final role = ref.read(authSessionControllerProvider).session?.role;
    context.go(AuthGuard.homeFor(role));
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionControllerProvider);
    return AuthWorkspace(
      title: 'Welcome back',
      description:
          'Sign in to manage your parking, gate passes, and demo wallet.',
      eyebrow: 'DRIVER ACCESS',
      icon: Icons.local_parking_outlined,
      formKey: _formKey,
      fields: [
        AppTextField(
          label: 'Email',
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          icon: Icons.mail_outline,
          autofillHints: const [AutofillHints.username],
          validator: Validators.email,
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _password,
          validator: (value) =>
              value == null || value.isEmpty ? 'Enter your password.' : null,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
        ),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: TextButton(
            onPressed: auth.isLoading
                ? null
                : () => context.go(RoutePaths.forgotPassword),
            child: const Text('Forgot password?'),
          ),
        ),
        AuthFeedback(message: auth.errorMessage),
        const SizedBox(height: AppSpacing.md),
        PrimaryButton(
          label: auth.isLoading ? 'Signing in…' : 'Sign in',
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        const SizedBox(height: AppSpacing.md),
        OutlinedButton(
          onPressed: auth.isLoading
              ? null
              : () => context.go(RoutePaths.register),
          child: const Text('Create account'),
        ),
        if (kIsWeb)
          TextButton(
            onPressed: auth.isLoading
                ? null
                : () => context.go(RoutePaths.adminLogin),
            child: const Text('Staff sign in'),
          ),
      ],
    );
  }
}
