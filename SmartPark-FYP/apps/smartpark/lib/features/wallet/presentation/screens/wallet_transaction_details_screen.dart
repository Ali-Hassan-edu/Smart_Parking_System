import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class WalletTransactionDetailsScreen extends StatelessWidget {
  const WalletTransactionDetailsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(
      feature: 'Wallet',
      title: 'Transaction details',
    );
  }
}
