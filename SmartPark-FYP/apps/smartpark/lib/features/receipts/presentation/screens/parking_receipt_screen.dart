import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class ParkingReceiptScreen extends StatelessWidget {
  const ParkingReceiptScreen({this.receiptId, super.key});

  final String? receiptId;

  @override
  Widget build(BuildContext context) {
    return PlaceholderScreen(
      feature: 'Receipts',
      title: 'Receipt',
      subtitle: receiptId,
    );
  }
}
