import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../../../core/widgets/hf_primary_button.dart';
import '../../domain/availability_month.dart';
import '../../domain/range_draft.dart';
import '../../domain/range_rules.dart';
import 'range_form.dart';
import 'slot_gap_field.dart';
import 'slot_rows.dart';

/// The write half of page 67 — the dates and days row, the slot card with the
/// gap between slots in it, the refusals that belong to the save as a whole,
/// and the button.
///
/// Rows rather than a widget, because the screen is a `ListView` and these
/// belong in its children: a `Column` inside it would take the scroll
/// position's place in the tree for nothing.
///
/// Left out entirely when the trainer is not approved — the screen draws its
/// status panel instead of a form whose save would 403.
List<Widget> availabilityFormRows({
  required RangeDraft draft,
  required DraftErrors errors,
  required RangeLimits limits,
  required int? savedGap,
  required String? addProblem,
  required bool busy,
  required String status,
  required VoidCallback onPickFrom,
  required VoidCallback onPickTo,
  required ValueChanged<RangePreset> onPreset,
  required ValueChanged<int> onWeekday,
  required ValueChanged<int> onGap,
  required VoidCallback onAddSlot,
  required ValueChanged<int> onRemoveSlot,
  required void Function(int index, bool isStart) onEditSlot,
  required VoidCallback onSave,
}) => [
  const HFSectionHead(title: 'Add availability'),
  RangeForm(
    draft: draft,
    errors: errors,
    enabled: !busy,
    onPickFrom: onPickFrom,
    onPickTo: onPickTo,
    onPreset: onPreset,
    onWeekday: onWeekday,
  ),
  const SizedBox(height: 14),
  SlotRows(
    slots: draft.slots,
    gap: draft.sessionBreak ?? savedGap ?? 0,
    gapField: savedGap == null
        ? null
        : SlotGapField(
            saved: savedGap,
            chosen: draft.sessionBreak ?? savedGap,
            limits: limits,
            error: errors.sessionBreak,
            note:
                'A slot longer than one session is split with this gap. '
                'A new gap also applies to saved slots.',
            onChanged: busy ? null : onGap,
          ),
    errors: errors.slots,
    enabled: !busy,
    onAdd: onAddSlot,
    onRemove: onRemoveSlot,
    onEdit: onEditSlot,
  ),
  for (final message in [...errors.general, ?addProblem])
    Padding(
      padding: const EdgeInsets.only(top: 7, left: 2),
      child: Text(
        message,
        style: const TextStyle(fontSize: 10, color: HFColors.primary),
      ),
    ),
  const SizedBox(height: 16),
  HFPrimaryButton(
    label: 'SAVE AVAILABILITY',
    busy: busy,
    trailingArrow: false,
    onPressed: onSave,
  ),
  ConstrainedBox(
    constraints: const BoxConstraints(minHeight: 24),
    child: Center(
      child: Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(
          status,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: HFColors.primary),
        ),
      ),
    ),
  ),
];
