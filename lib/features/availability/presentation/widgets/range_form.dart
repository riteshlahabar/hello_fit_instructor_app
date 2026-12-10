import 'package:flutter/material.dart';

import '../../../../core/dates/app_date.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_list_pieces.dart';
import '../../../onboarding/presentation/widgets/wizard_field.dart';
import '../../domain/range_draft.dart';
import '../../domain/range_rules.dart';

const _weekdayLabels = ['Su', 'Mo', 'Tu', 'We', 'Th', 'Fr', 'Sa'];

/// The From/To row, the three presets and the weekday toggles — the one
/// mechanism page 67 saves by (client, 02-12-2026).
///
/// Weekly, monthly and a single date differ only in how wide the range is, so
/// a preset fills the To date in and nothing else: the payload is the same at
/// every width.
class RangeForm extends StatelessWidget {
  const RangeForm({
    super.key,
    required this.draft,
    required this.errors,
    required this.enabled,
    required this.onPickFrom,
    required this.onPickTo,
    required this.onPreset,
    required this.onWeekday,
  });

  final RangeDraft draft;
  final DraftErrors errors;
  final bool enabled;
  final VoidCallback onPickFrom;
  final VoidCallback onPickTo;
  final ValueChanged<RangePreset> onPreset;
  final ValueChanged<int> onWeekday;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: WizardField(
                label: 'FROM DATE *',
                error: errors.fromDate,
                child: _DateBox(
                  date: draft.fromDate,
                  enabled: enabled,
                  onTap: onPickFrom,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WizardField(
                label: 'TO DATE *',
                error: errors.toDate,
                child: _DateBox(
                  date: draft.toDate,
                  enabled: enabled && draft.preset == RangePreset.custom,
                  onTap: onPickTo,
                ),
              ),
            ),
          ],
        ),
        HFFilterChips<RangePreset>(
          values: RangePreset.values,
          labelOf: (preset) => preset.label,
          selected: draft.preset,
          onSelect: enabled ? onPreset : (_) {},
        ),
        const SizedBox(height: 16),
        const Text(
          'DAYS IN THIS RANGE *',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (final (weekday, label) in _weekdayLabels.indexed) ...[
              if (weekday > 0) const SizedBox(width: 5),
              Expanded(
                child: _DayToggle(
                  label: label,
                  on: draft.weekdays.contains(weekday),
                  onTap: enabled ? () => onWeekday(weekday) : null,
                ),
              ),
            ],
          ],
        ),
        if (errors.weekdays case final message?)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 2),
            child: Text(
              message,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
      ],
    );
  }
}

/// A read-only `dd-mm-yyyy` box that opens the date picker. Disabled under a
/// preset, which owns the To date.
class _DateBox extends StatelessWidget {
  const _DateBox({
    required this.date,
    required this.enabled,
    required this.onTap,
  });

  final DateTime? date;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: enabled ? onTap : null,
      child: IgnorePointer(
        child: WizardInput(
          controller: TextEditingController(
            text: date == null ? '' : formatDdMmYyyy(date!),
          ),
          hint: 'DD-MM-YYYY',
          enabled: enabled,
        ),
      ),
    );
  }
}

/// `.switch` on a day, compressed to the one-row form the 02-12-2026 shape
/// draws: `Su(off) Mo(ON) Tu(ON) …`.
class _DayToggle extends StatelessWidget {
  const _DayToggle({required this.label, required this.on, this.onTap});

  final String label;
  final bool on;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        height: 38,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: on ? HFColors.primary : HFColors.white,
          border: Border.all(color: on ? HFColors.primary : HFColors.line),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: on ? Colors.white : HFColors.muted,
          ),
        ),
      ),
    );
  }
}
