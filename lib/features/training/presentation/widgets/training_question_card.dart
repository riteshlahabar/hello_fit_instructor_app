import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// One question with its Yes and No buttons, and the message under them when
/// it is unanswered or wrong.
class TrainingQuestionCard extends StatelessWidget {
  const TrainingQuestionCard({
    super.key,
    required this.number,
    required this.question,
    required this.answer,
    this.error,
    this.onAnswer,
  });

  final int number;
  final String question;

  /// true = Yes, null = not answered yet.
  final bool? answer;
  final String? error;

  /// Null while a submission is on its way.
  final ValueChanged<bool>? onAnswer;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: HFColors.white,
        border: Border.all(
          color: error == null ? HFColors.line : HFColors.primary,
        ),
        borderRadius: BorderRadius.circular(HFRadius.card),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text.rich(
            TextSpan(
              text: '$number. $question',
              children: const [
                TextSpan(
                  text: ' *',
                  style: TextStyle(color: HFColors.primary),
                ),
              ],
            ),
            style: const TextStyle(
              fontSize: 13,
              height: 1.5,
              fontWeight: FontWeight.w600,
              color: HFColors.ink,
            ),
          ),
          const SizedBox(height: 11),
          Row(
            children: [
              Expanded(child: _choice('Yes', true)),
              const SizedBox(width: 9),
              Expanded(child: _choice('No', false)),
            ],
          ),
          if (error case final message?)
            Padding(
              padding: const EdgeInsets.only(top: 7, left: 2),
              child: Text(
                message,
                style: const TextStyle(fontSize: 11, color: HFColors.primary),
              ),
            ),
        ],
      ),
    );
  }

  Widget _choice(String label, bool value) {
    final selected = answer == value;

    return Semantics(
      button: true,
      selected: selected,
      child: Material(
        color: selected ? HFColors.primary : HFColors.soft,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onAnswer == null ? null : () => onAnswer!(value),
          borderRadius: BorderRadius.circular(12),
          child: SizedBox(
            height: 46,
            child: Center(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                  color: selected ? Colors.white : HFColors.ink,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
