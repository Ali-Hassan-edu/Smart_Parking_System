import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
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
    if (_formKey.currentState?.validate() == false) {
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
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(AppSpacing.lg),
          children: [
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
              label: auth.isLoading ? 'Signing in' : 'Sign in',
              onPressed: auth.isLoading ? null : _submit,
            ),
            const SizedBox(height: AppSpacing.sm),
            PrimaryButton(
              label: 'Create account',
              onPressed: () => context.go(RoutePaths.register),
            ),
          ],
        ),
      ),
    );
  }
}
