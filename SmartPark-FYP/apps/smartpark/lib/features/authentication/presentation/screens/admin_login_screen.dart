import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:smartpark/core/enums/user_role.dart';
import 'package:smartpark/core/routing/auth_guard.dart';
import 'package:smartpark/core/routing/route_paths.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/domain/entities/login_credentials.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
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
  String? _message;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final signedIn = await ref
        .read(authSessionControllerProvider.notifier)
        .login(
          LoginCredentials(email: _email.text.trim(), password: _password.text),
        );
    if (!signedIn || !mounted) {
      return;
    }
    final role = ref.read(authSessionControllerProvider).session?.role;
    if (role != UserRole.administrator && role != UserRole.operator) {
      await ref.read(authSessionControllerProvider.notifier).logout();
      setState(() => _message = 'This entrance is for staff accounts.');
      return;
    }
    if (mounted) {
      context.go(AuthGuard.homeFor(role));
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = ref.watch(authSessionControllerProvider);
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: 'Back',
          onPressed: () => context.go(RoutePaths.login),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('Administrator login'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.lg),
        children: [
          AppTextField(label: 'Email', controller: _email),
          const SizedBox(height: AppSpacing.md),
          PasswordField(controller: _password),
          if (_message != null || auth.errorMessage != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_message ?? auth.errorMessage!),
          ],
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: 'Sign in',
            onPressed: auth.isLoading ? null : _submit,
          ),
        ],
      ),
    );
  }
}
