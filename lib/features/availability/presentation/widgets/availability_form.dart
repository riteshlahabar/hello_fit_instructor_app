import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../../../core/widgets/hf_primary_button.dart';
import '../../domain/range_draft.dart';
import '../../domain/range_rules.dart';
import 'range_form.dart';
import 'session_break_field.dart';
import 'slot_rows.dart';

/// The write half of page 67 — the dates and days row, the break between
/// sessions, the slot card, the refusals that belong to the save as a whole,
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
  required int? savedBreak,
  required bool busy,
  required String status,
  required VoidCallback onPickFrom,
  required VoidCallback onPickTo,
  required ValueChanged<RangePreset> onPreset,
  required ValueChanged<int> onWeekday,
  required ValueChanged<String> onBreak,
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
  if (savedBreak != null)
    SessionBreakField(
      text: draft.sessionBreak ?? '$savedBreak',
      error: errors.sessionBreak,
      onChanged: busy ? null : onBreak,
    ),
  SlotRows(
    slots: draft.slots,
    errors: errors.slots,
    enabled: !busy,
    onAdd: onAddSlot,
    onRemove: onRemoveSlot,
    onEdit: onEditSlot,
  ),
  for (final message in errors.general)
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
