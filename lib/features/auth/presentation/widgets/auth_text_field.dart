import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// One labelled field of page 09's form, with its own error line.
///
/// Transcribed from the pack's `input` rule: 46px tall, 12px radius, cream
/// ground, 11px text, and a 10px bold label above it. A compulsory field keeps
/// its `*` in the label text the caller passes, so the star is never implied.
///
/// The error is rendered *under this field* rather than collected into one
/// summary: the project rule is that a failing field says what is wrong and is
/// highlighted where the person is looking.
class AuthTextField extends StatelessWidget {
  const AuthTextField({
    super.key,
    required this.label,
    required this.controller,
    required this.hint,
    this.error,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.words,
    this.onChanged,
    this.onSubmitted,
  });

  final String label;
  final TextEditingController controller;
  final String hint;
  final String? error;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  Widget build(BuildContext context) {
    final failed = error != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Container(
          height: 46,
          decoration: BoxDecoration(
            color: HFColors.white,
            border: Border.all(
              color: failed ? HFColors.primary : const Color(0xFFE8DCCF),
            ),
            borderRadius: BorderRadius.circular(12),
          ),
          // `isDense` with no vertical padding makes InputDecorator size its
          // content to the text alone (~18px); the 46px box then stretches the
          // render object and the text is left sitting on the top border.
          // `textAlignVertical` cannot fix that — it centres within the
          // decorator's own 18px, not within this box — so the decorator is
          // centred in the box instead. Same result as `wizard_field.dart`,
          // which gets there with padding and no fixed height.
          child: Center(
            child: TextField(
              controller: controller,
              keyboardType: keyboardType,
              textCapitalization: textCapitalization,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
              decoration: InputDecoration(
                border: InputBorder.none,
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(horizontal: 11),
                hintText: hint,
                hintStyle: const TextStyle(
                  fontSize: 11,
                  color: Color(0xFFB2A69B),
                ),
              ),
            ),
          ),
        ),
        if (failed)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 2),
            child: Text(
              error!,
              style: const TextStyle(fontSize: 9, color: HFColors.primary),
            ),
          ),
      ],
    );
  }
}
