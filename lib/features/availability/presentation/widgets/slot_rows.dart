import 'package:flutter/material.dart';

import '../../../../core/dates/app_clock.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../domain/range_draft.dart';
import '../../domain/slot_gap.dart';

/// `.slots` — the time-slot card: `＋ Add slot`, the gap between slots, one
/// `[start] to [end] ×` row per band, the row's own message under it.
class SlotRows extends StatelessWidget {
  const SlotRows({
    super.key,
    required this.slots,
    required this.gap,
    required this.gapField,
    required this.errors,
    required this.enabled,
    required this.onAdd,
    required this.onRemove,
    required this.onEdit,
  });

  final List<DraftSlot> slots;

  /// Minutes to keep between two slots; closer ones get a warning.
  final int gap;

  /// The gap's own control. Null when the API is too old to send a gap.
  final Widget? gapField;

  /// Keyed by row index — [DraftErrors.slots].
  final Map<int, String> errors;
  final bool enabled;
  final VoidCallback onAdd;
  final ValueChanged<int> onRemove;

  /// Row index, and whether the start or the end was tapped.
  final void Function(int index, bool isStart) onEdit;

  @override
  Widget build(BuildContext context) {
    final closeRows = closeSlotRows(slots, gap);

    return HFCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Training time slots',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700),
              ),
              _AddButton(onTap: enabled ? onAdd : null),
            ],
          ),
          if (gapField case final field?) ...[
            const SizedBox(height: 11),
            field,
          ],
          for (final (index, slot) in slots.indexed) ...[
            const SizedBox(height: 9),
            Row(
              children: [
                Expanded(
                  child: _TimeBox(
                    label: formatClockMinutes(slot.startMinute),
                    onTap: enabled ? () => onEdit(index, true) : null,
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 7),
                  child: Text(
                    'to',
                    style: TextStyle(fontSize: 10, color: HFColors.muted),
                  ),
                ),
                Expanded(
                  child: _TimeBox(
                    label: formatClockMinutes(slot.endMinute),
                    onTap: enabled ? () => onEdit(index, false) : null,
                  ),
                ),
                IconButton(
                  onPressed: enabled ? () => onRemove(index) : null,
                  icon: const Icon(Icons.close_rounded, size: 17),
                  color: HFColors.statusTag,
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Remove slot ${index + 1}',
                ),
              ],
            ),
            if (errors[index] case final message?)
              Padding(
                padding: const EdgeInsets.only(left: 2, top: 2),
                child: Text(
                  message,
                  style: const TextStyle(fontSize: 10, color: HFColors.primary),
                ),
              ),
            if (closeRows.contains(index)) _CloseWarning(gap: gap),
          ],
        ],
      ),
    );
  }
}

/// A warning, not a refusal: the save still goes through.
class _CloseWarning extends StatelessWidget {
  const _CloseWarning({required this.gap});

  final int gap;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(top: 6),
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
      decoration: BoxDecoration(
        color: HFColors.tileWarnBg,
        borderRadius: BorderRadius.circular(HFRadius.symbol),
      ),
      child: Text(
        'Less than $gap min between these slots. If one is booked, the other '
        'will not be offered.',
        style: const TextStyle(fontSize: 10, color: HFColors.tileWarnInk),
      ),
    );
  }
}

/// `.add` — the pale orange `＋ Add slot` control.
class _AddButton extends StatelessWidget {
  const _AddButton({this.onTap});

  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: onTap == null ? .5 : 1,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(HFRadius.symbol),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 7),
          decoration: BoxDecoration(
            color: const Color(0xFFFAE3D9),
            borderRadius: BorderRadius.circular(HFRadius.symbol),
          ),
          child: const Text(
            '+ Add slot',
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w600,
              color: Color(0xFFB63827),
            ),
          ),
        ),
      ),
    );
  }
}

/// `.slot input` — a read-only box that opens the time picker.
class _TimeBox extends StatelessWidget {
  const _TimeBox({required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(HFRadius.symbol),
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: onTap == null ? HFColors.soft : const Color(0xFFFFFAF5),
          border: Border.all(color: HFColors.line),
          borderRadius: BorderRadius.circular(HFRadius.symbol),
        ),
        child: Text(
          label,
          style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w500),
        ),
      ),
    );
  }
}
