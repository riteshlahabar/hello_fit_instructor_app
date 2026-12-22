import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../onboarding/presentation/widgets/wizard_field.dart';

/// *Break between sessions* (client, 22-12-2026) — the minutes this trainer
/// keeps free between two sessions. One value per trainer, not per slot.
///
/// [text] is the owner's: what was typed, or the saved value until then. The
/// controller only follows it, so a re-read or a month change cannot leave the
/// box showing something else than what will be saved.
class SessionBreakField extends StatefulWidget {
  const SessionBreakField({
    super.key,
    required this.text,
    this.error,
    this.onChanged,
  });

  final String text;
  final String? error;

  /// Null draws the field read-only.
  final ValueChanged<String>? onChanged;

  @override
  State<SessionBreakField> createState() => _SessionBreakFieldState();
}

class _SessionBreakFieldState extends State<SessionBreakField> {
  late final _controller = TextEditingController(text: widget.text);

  @override
  void didUpdateWidget(SessionBreakField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.text != _controller.text) _controller.text = widget.text;
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return WizardField(
      label: 'BREAK BETWEEN SESSIONS (MINUTES) *',
      error: widget.error,
      child: WizardInput(
        controller: _controller,
        keyboardType: TextInputType.number,
        maxLength: 4,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        enabled: widget.onChanged != null,
        onChanged: widget.onChanged,
      ),
    );
  }
}
