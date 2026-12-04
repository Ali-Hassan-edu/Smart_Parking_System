import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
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
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Form(
        key: _formKey,
        child: ListView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          padding: EdgeInsets.zero,
          children: [
            const AuthHeader(
              title: 'Welcome back',
              subtitle: 'Sign in to manage parking, tickets, and the demo wallet.',
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    label: 'Email',
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    validator: Validators.email,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  PasswordField(controller: _password),
                  if (auth.errorMessage != null) ...[
                    const SizedBox(height: AppSpacing.md),
                    _AuthMessage(message: auth.errorMessage!),
                  ],
                  const SizedBox(height: AppSpacing.lg),
                  PrimaryButton(
                    label: auth.isLoading ? 'Signing in' : 'Sign in',
                    onPressed: auth.isLoading ? null : _submit,
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  TextButton(
                    onPressed: () => context.go(RoutePaths.register),
                    child: const Text('Create account'),
                  ),
                  TextButton(
                    onPressed: () => context.go(RoutePaths.forgotPassword),
                    child: const Text('Forgot password'),
                  ),
                  if (kIsWeb)
                    TextButton(
                      onPressed: () => context.go(RoutePaths.adminLogin),
                      child: const Text('Staff sign in'),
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

class _AuthMessage extends StatelessWidget {
  const _AuthMessage({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(message, style: const TextStyle(color: AppColors.occupied)),
    );
  }
}
