import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The yes/no before a delete that the customer side can feel: dropping a
/// range takes every weekday and slot row it wrote out of the booking grid.
///
/// No explanatory line inside it — the client's copy rule. The title asks,
/// [subject] names what would go.
Future<bool> confirmRemove(
  BuildContext context, {
  required String title,
  required String subject,
}) async {
  final answer = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      backgroundColor: HFColors.white,
      title: Text(title, style: const TextStyle(fontSize: 14)),
      content: Text(
        subject,
        style: const TextStyle(fontSize: 12, color: HFColors.muted),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(false),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(true),
          style: TextButton.styleFrom(foregroundColor: HFColors.primary),
          child: const Text('Remove'),
        ),
      ],
    ),
  );

  return answer ?? false;
}
