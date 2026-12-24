import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/trainer_rules.dart';

/// The Rules & Regulations, scrolling inside their own frame on page 21.
class RulesPanel extends StatefulWidget {
  const RulesPanel({super.key, required this.rules});

  final TrainerRules rules;

  @override
  State<RulesPanel> createState() => _RulesPanelState();
}

class _RulesPanelState extends State<RulesPanel> {
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rules = widget.rules;

    return Container(
      height: 200,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(11),
        border: Border.all(color: const Color(0xFFE8DCCF)),
      ),
      child: Scrollbar(
        controller: _scroll,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _scroll,
          padding: const EdgeInsets.fromLTRB(13, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (rules.notice.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Text(
                    rules.notice,
                    style: const TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                      color: HFColors.statusTag,
                    ),
                  ),
                ),
              for (final (index, rule) in rules.rules.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 9),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 20,
                        child: Text('${index + 1}.', style: _text),
                      ),
                      Expanded(child: Text(rule, style: _text)),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  static const _text = TextStyle(fontSize: 11, height: 1.5);
}
