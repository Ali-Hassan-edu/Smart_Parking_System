import 'package:flutter/material.dart';
import 'package:smartpark/shared/widgets/common/placeholder_screen.dart';

class TicketExpiredScreen extends StatelessWidget {
  const TicketExpiredScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const PlaceholderScreen(feature: 'Tickets', title: 'Ticket expired');
  }
}
