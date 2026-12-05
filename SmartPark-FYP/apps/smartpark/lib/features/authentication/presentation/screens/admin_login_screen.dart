import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/core/utils/validators.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/features/authentication/presentation/widgets/auth_workspace.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/shared/widgets/inputs/password_field.dart';

class AdminLoginScreen extends ConsumerStatefulWidget {
  const AdminLoginScreen({super.key});

  @override
  ConsumerState<AdminLoginScreen> createState() => _AdminLoginScreenState();
}

class _AdminLoginScreenState extends ConsumerState<AdminLoginScreen> {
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
          staffOnly: true,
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
      title: 'Staff sign in',
      description:
          'Use your assigned operator or administrator account to open the parking console.',
      eyebrow: 'STAFF ACCESS',
      brandTitle: 'SmartPark operations',
      brandDescription:
          'Monitor live bays, manage parking activity, and review gate events from your assigned workspace.',
      icon: Icons.space_dashboard_outlined,
      formKey: _formKey,
      fields: [
        AppTextField(
          label: 'Work email',
          controller: _email,
          icon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          validator: Validators.email,
          autofillHints: const [AutofillHints.username],
        ),
        const SizedBox(height: AppSpacing.md),
        PasswordField(
          controller: _password,
          validator: (value) =>
              value == null || value.isEmpty ? 'Enter your password.' : null,
          autofillHints: const [AutofillHints.password],
          onSubmitted: (_) => _submit(),
        ),
        AuthFeedback(message: auth.errorMessage),
        const SizedBox(height: AppSpacing.lg),
        PrimaryButton(
          label: auth.isLoading ? 'Signing in…' : 'Open staff console',
          icon: Icons.arrow_forward,
          isLoading: auth.isLoading,
          onPressed: _submit,
        ),
        TextButton(
          onPressed: auth.isLoading ? null : () => context.go(RoutePaths.login),
          child: const Text('Back to driver sign in'),
        ),
      ],
    );
  }
}
