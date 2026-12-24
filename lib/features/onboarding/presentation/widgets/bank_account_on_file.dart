import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The "Account on file: 50100123456789" strip at the top of page 20: the
/// trainer's own number, in full (client, 24-12-2026).
class BankAccountOnFile extends StatelessWidget {
  const BankAccountOnFile({super.key, required this.number});

  final String number;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: HFColors.soft,
          borderRadius: BorderRadius.circular(13),
        ),
        child: Text(
          'Account on file: $number',
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }
}
