import 'package:flutter/material.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorExitValidationScreen extends StatefulWidget {
  const OperatorExitValidationScreen({super.key});

  @override
  State<OperatorExitValidationScreen> createState() => _OperatorExitValidationScreenState();
}

class _OperatorExitValidationScreenState extends State<OperatorExitValidationScreen> {
  final _sessionId = TextEditingController();
  final _api = const ParkingLifecycleApi();
  String? _message;

  Future<void> _exit() async {
    if (_sessionId.text.trim().isEmpty) {
      setState(() => _message = 'Enter the session id.');
      return;
    }
    try {
      await _api.authorizeExit(_sessionId.text.trim());
      setState(() => _message = 'Exit authorized. Payment must already be recorded.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    }
  }

  @override
  void dispose() {
    _sessionId.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Exit validation')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('Exit stays closed until the session is paid and the server accepts the request.'),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _sessionId, decoration: const InputDecoration(labelText: 'Session id')),
          const SizedBox(height: AppSpacing.md),
          PrimaryButton(label: 'Authorize exit', onPressed: _exit),
          if (_message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_message!),
          ],
        ],
      ),
    );
  }
}