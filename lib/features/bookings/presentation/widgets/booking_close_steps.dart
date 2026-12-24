import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_action_pair.dart';
import '../../../../core/widgets/hf_note_field.dart';
import '../../../../core/widgets/hf_otp_boxes.dart';
import '../../domain/booking_request.dart';
import 'reason_list.dart';

/// The states of page 32's session card, split out of
/// `booking_close_actions.dart` to keep both files inside the 200-line rule.
/// Everything here is stateless — the card owns the state and passes it down.

/// The pair of buttons the card opens on. The first reads **Start session**
/// until the session has started and **End session** after it. Either may be
/// disabled: the server says what the booking's status still allows.
class CloseChoices extends StatelessWidget {
  const CloseChoices({
    super.key,
    required this.canStart,
    required this.canEnd,
    required this.canCancel,
    required this.onStart,
    required this.onEnd,
    required this.onCancel,
  });

  final bool canStart;
  final bool canEnd;
  final bool canCancel;
  final VoidCallback onStart;
  final VoidCallback onEnd;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        HFActionPair(
          secondaryLabel: 'Cancel',
          primaryLabel: canEnd ? 'End session' : 'Start session',
          onSecondary: canCancel ? onCancel : null,
          onPrimary: canEnd
              ? onEnd
              : canStart
              ? onStart
              : null,
        ),
        const SizedBox(height: 12),
        HFFinePrint(
          icon: Icons.verified_outlined,
          text: canEnd
              ? 'End the session once it is over — the client reads you their '
                    'four-digit End OTP and your earning for it is raised.'
              : 'Start the session on its day, when you are with the client — '
                    'they read you their four-digit Start OTP. Cancel only if '
                    'the session did not happen.',
        ),
      ],
    );
  }
}

/// The step that starts or ends the session: page 8's own OTP boxes, four
/// wide. The code is the client's, so typing it is what proves the two met.
class OtpStep extends StatelessWidget {
  const OtpStep({
    super.key,
    required this.label,
    required this.confirmLabel,
    required this.busy,
    required this.onCode,
    required this.onBack,
    required this.onConfirm,
  });

  final String label;
  final String confirmLabel;
  final bool busy;
  final ValueChanged<String> onCode;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: HFColors.ink,
          ),
        ),
        const SizedBox(height: 9),
        OtpBoxes(length: 4, onChanged: onCode, onCompleted: (_) => onConfirm()),
        const SizedBox(height: 13),
        HFActionPair(
          secondaryLabel: 'Back',
          primaryLabel: confirmLabel,
          busy: busy,
          onSecondary: onBack,
          onPrimary: onConfirm,
        ),
      ],
    );
  }
}

/// The cancellation step. The chosen reason decides the status the backend
/// writes — [isClientAbsent] is the branch that matters.
class CancelStep extends StatelessWidget {
  const CancelStep({
    super.key,
    required this.busy,
    required this.reason,
    required this.note,
    required this.onReason,
    required this.onBack,
    required this.onConfirm,
  });

  final bool busy;
  final String? reason;
  final TextEditingController note;
  final ValueChanged<String> onReason;
  final VoidCallback onBack;
  final VoidCallback onConfirm;

  bool get _isOther => reason == cancellationReasons.last;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        ReasonList(
          reasons: cancellationReasons,
          selected: reason,
          onSelect: onReason,
        ),
        const SizedBox(height: 13),
        HFNoteField(
          label: _isOther
              ? 'Reason (required)'
              : 'Anything the client should know (optional)',
          hint: 'Add a short note for the client and our team',
          controller: note,
          enabled: !busy,
          lines: 2,
        ),
        const SizedBox(height: 13),
        HFActionPair(
          secondaryLabel: 'Back',
          primaryLabel: 'Cancel Booking',
          danger: true,
          busy: busy,
          onSecondary: onBack,
          onPrimary: onConfirm,
        ),
      ],
    );
  }
}

/// The one line a failed attempt reports in. Fixed height, so the card does
/// not jump when a message appears.
class CloseStatusLine extends StatelessWidget {
  const CloseStatusLine({super.key, required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 28,
      child: Center(
        child: Text(
          text,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: HFColors.primary),
        ),
      ),
    );
  }
}
