import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/authentication/presentation/providers/auth_session_provider.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/widgets/inputs/app_text_field.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _email = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  String? _message;
  var _sending = false;

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_formKey.currentState?.validate() == false) {
      return;
    }
    setState(() {
      _sending = true;
      _message = null;
    });
    final error = await ref
        .read(authSessionControllerProvider.notifier)
        .sendPasswordReset(_email.text.trim());
    if (!mounted) {
      return;
    }
    setState(() {
      _sending = false;
      _message =
          error ??
          'If an account exists for that email, a reset message has been sent.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        leading: const AppBackButton(),
        title: const Text('Forgot password'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            padding: const EdgeInsets.all(AppSpacing.lg),
            children: [
              const Text(
                'Enter the email for your SmartPark account. The reset link is sent by Supabase Auth.',
              ),
              const SizedBox(height: AppSpacing.md),
              AppTextField(
                label: 'Email',
                controller: _email,
                validator: (value) => value != null && value.contains('@')
                    ? null
                    : 'Enter an email',
              ),
              if (_message != null) ...[
                const SizedBox(height: AppSpacing.md),
                Text(_message!),
              ],
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                label: _sending ? 'Sending' : 'Send reset email',
                onPressed: _sending ? null : _submit,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
