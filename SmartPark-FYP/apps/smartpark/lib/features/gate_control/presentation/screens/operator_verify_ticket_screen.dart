import 'package:flutter/material.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:smartpark/core/network/api_exception.dart';
import 'package:smartpark/core/theme/app_colors.dart';
import 'package:smartpark/core/theme/app_spacing.dart';
import 'package:smartpark/features/sessions/data/parking_lifecycle_api.dart';
import 'package:smartpark/shared/widgets/buttons/primary_button.dart';
import 'package:smartpark/shared/navigation/app_back_button.dart';

class OperatorVerifyTicketScreen extends StatefulWidget {
  const OperatorVerifyTicketScreen({super.key});

  @override
  State<OperatorVerifyTicketScreen> createState() => _OperatorVerifyTicketScreenState();
}

class _OperatorVerifyTicketScreenState extends State<OperatorVerifyTicketScreen> {
  final _token = TextEditingController();
  final _api = const ParkingLifecycleApi();
  var _scanning = false;
  var _busy = false;
  String? _message;

  Future<void> _authorize(String token) async {
    setState(() => _busy = true);
    try {
      final result = await _api.authorizeEntry(token);
      setState(() => _message = 'Entry authorized for session ${result['sessionId']}.');
    } on ApiException catch (error) {
      setState(() => _message = error.message);
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }

  @override
  void dispose() {
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(leading: const AppBackButton(), title: const Text('Verify ticket')),
      body: ListView(
        padding: const EdgeInsets.all(AppSpacing.md),
        children: [
          const Text('The server checks the ticket. A matching code does not open the gate by itself.'),
          const SizedBox(height: AppSpacing.md),
          TextField(controller: _token, decoration: const InputDecoration(labelText: 'Ticket code')),
          const SizedBox(height: AppSpacing.sm),
          PrimaryButton(
            label: _busy ? 'Checking' : 'Authorize entry',
            onPressed: _busy ? null : () => _authorize(_token.text),
          ),
          const SizedBox(height: AppSpacing.sm),
          OutlinedButton(
            onPressed: () => setState(() => _scanning = !_scanning),
            child: Text(_scanning ? 'Hide scanner' : 'Scan QR'),
          ),
          if (_scanning)
            SizedBox(
              height: 240,
              child: MobileScanner(
                onDetect: (capture) {
                  final value = capture.barcodes.isEmpty ? null : capture.barcodes.first.rawValue;
                  if (value != null && value.isNotEmpty && !_busy) {
                    _token.text = value;
                    _authorize(value);
                    setState(() => _scanning = false);
                  }
                },
              ),
            ),
          if (_message != null) ...[
            const SizedBox(height: AppSpacing.md),
            Text(_message!),
          ],
        ],
      ),
    );
  }
}