import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/cards/app_card.dart';

class WalletCard extends StatelessWidget {
  const WalletCard({
    required this.balanceLabel,
    this.accountLabel,
    this.onTap,
    super.key,
  });

  final String balanceLabel;
  final String? accountLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      onTap: onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(balanceLabel.toString()),
          if (accountLabel != null) Text(accountLabel!),
        ],
      ),
    );
  }
}
