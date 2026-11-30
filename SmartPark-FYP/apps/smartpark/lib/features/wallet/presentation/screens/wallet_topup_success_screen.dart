import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class WalletTopupSuccessScreen extends StatelessWidget {
  const WalletTopupSuccessScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Wallet',
      title: 'Top-up successful',
    );
  }
}
