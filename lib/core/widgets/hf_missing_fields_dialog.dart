import 'package:flutter/material.dart';

import '../forms/form_anchors.dart';
import '../forms/form_errors.dart';
import '../theme/tokens.dart';

/// The box a failed save opens (client, 02-12-2026): every missing field with
/// its own message, and OK. The look of `confirm_remove.dart`.
class HFMissingFieldsDialog extends StatelessWidget {
  const HFMissingFieldsDialog({super.key, required this.lines});

  final List<String> lines;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: HFColors.white,
      scrollable: true,
      title: const Text(
        'Please complete these fields',
        style: TextStyle(fontSize: 14),
      ),
      content: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [for (final line in lines) _Bullet(line)],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          style: TextButton.styleFrom(foregroundColor: HFColors.primary),
          child: const Text('OK'),
        ),
      ],
    );
  }
}

class _Bullet extends StatelessWidget {
  const _Bullet(this.line);

  final String line;

  @override
  Widget build(BuildContext context) {
    const style = TextStyle(fontSize: 12, height: 1.4, color: HFColors.ink);

    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('•  ', style: style),
          Expanded(child: Text(line, style: style)),
        ],
      ),
    );
  }
}

Future<void> showMissingFields(BuildContext context, List<String> lines) =>
    showDialog<void>(
      context: context,
      builder: (_) => HFMissingFieldsDialog(lines: lines),
    );

/// The whole answer to a form that will not save: the box, then the first
/// invalid field scrolled to and focused.
Future<void> showFormErrors(
  BuildContext context,
  FormErrors errors,
  FormAnchors anchors,
) async {
  final first = errors.firstInvalidKey;
  if (first == null) return;
  await showMissingFields(context, errors.lines);
  await anchors.reveal(first);
}
