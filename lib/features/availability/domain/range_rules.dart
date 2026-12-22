import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import 'availability_month.dart';
import 'range_draft.dart';

/// Page 67's rules, the mirror of the API's `range.validator.ts`.
///
/// Kept out of [RangeDraft] so the draft stays the state and this stays the
/// judgement — and so neither file runs past 200 lines. Pure: everything the
/// rules need arrives in [limits] and [today], because the window, the step
/// and the caps are `app_settings` policy and must not be copied into the app.
DraftErrors draftErrors(
  RangeDraft draft, {
  required RangeLimits limits,
  DateTime? today,
}) => draft.isBreakOnly
    ? DraftErrors(sessionBreak: _breakError(draft, limits))
    : DraftErrors(
        fromDate: _fromError(draft, today),
        toDate: _toError(draft, limits),
        weekdays: _weekdayError(draft),
        slots: _slotErrors(draft, limits),
        sessionBreak: _breakError(draft, limits),
        general: [..._countErrors(draft, limits), ..._overlapErrors(draft)],
      );

String? _breakError(RangeDraft draft, RangeLimits limits) {
  final typed = draft.sessionBreak;
  if (typed == null) return null;
  if (typed.isEmpty) return 'Enter the break between sessions';

  final minutes = int.tryParse(typed);
  if (minutes == null) {
    return 'Break between sessions must be a whole number of minutes';
  }
  if (minutes < limits.minSessionGapMin || minutes > limits.maxSessionGapMin) {
    return 'Break between sessions must be between '
        '${limits.minSessionGapMin} and ${limits.maxSessionGapMin} minutes';
  }

  return null;
}

String? _fromError(RangeDraft draft, DateTime? today) {
  if (draft.fromDate == null) return 'From date is required';

  // Equal is fine: From = To is the "any single date" case.
  if (today != null && calendarDaysApart(today, draft.fromDate!) < 0) {
    return 'From date cannot be in the past '
        '(today is ${formatDdMmYyyy(today)})';
  }

  return null;
}

String? _toError(RangeDraft draft, RangeLimits limits) {
  if (draft.toDate == null) return 'To date is required';
  if (draft.fromDate == null) return null;

  final span = calendarDaysApart(draft.fromDate!, draft.toDate!);
  if (span < 0) return 'To date cannot be before From date';
  if (span > limits.maxRangeDays) {
    return 'A range cannot be longer than ${limits.maxRangeDays} days';
  }

  return null;
}

String? _weekdayError(RangeDraft draft) {
  if (draft.weekdays.isEmpty) return 'Pick at least one day';
  if (draft.fromDate == null || draft.toDate == null) return null;

  final span = calendarDaysApart(draft.fromDate!, draft.toDate!);
  if (span < 0) return null;

  // A range can be narrower than a week — "Tuesdays, 07-12-2026 to
  // 07-12-2026" when the 7th is a Monday saves no rows at all and would read
  // back as "saved" having changed nothing. Past seven days every weekday has
  // come round, so only the first week is worth checking.
  for (var offset = 0; offset <= (span < 6 ? span : 6); offset += 1) {
    final day = draft.fromDate!.add(Duration(days: offset));
    if (draft.weekdays.contains(apiWeekday(day))) return null;
  }

  return 'None of the chosen days fall between '
      '${formatDdMmYyyy(draft.fromDate!)} and '
      '${formatDdMmYyyy(draft.toDate!)}';
}

Map<int, String> _slotErrors(RangeDraft draft, RangeLimits limits) {
  final errors = <int, String>{};

  for (final (index, slot) in draft.slots.indexed) {
    if (slot.endMinute <= slot.startMinute) {
      errors[index] = 'The end time must be after the start time';
      // The remaining checks would pile three messages onto one bad row.
      continue;
    }
    if (slot.startMinute % limits.stepMinutes != 0 ||
        slot.endMinute % limits.stepMinutes != 0) {
      errors[index] = 'Times must fall on ${limits.stepMinutes}-minute steps';
      continue;
    }
    if (slot.startMinute < limits.openMinute ||
        slot.endMinute > limits.closeMinute) {
      errors[index] =
          'Must sit between ${limits.openTime} and ${limits.closeTime}';
    }
  }

  return errors;
}

List<String> _countErrors(RangeDraft draft, RangeLimits limits) =>
    switch (draft.slots.length) {
      0 => const ['Add at least one time slot'],
      final count when count > limits.maxSlots => [
        'A range may hold at most ${limits.maxSlots} time slots',
      ],
      _ => const [],
    };

/// Two slots of **one** save covering the same minutes are a duplicate, not a
/// wider window. Overlap across different saved ranges is legal — ranges add
/// up (client, 02-12-2026).
List<String> _overlapErrors(RangeDraft draft) {
  final sorted = draft.slots.indexed.toList()
    ..sort((a, b) => a.$2.startMinute.compareTo(b.$2.startMinute));
  final errors = <String>[];

  for (var i = 1; i < sorted.length; i += 1) {
    final previous = sorted[i - 1];
    final current = sorted[i];
    if (current.$2.startMinute < previous.$2.endMinute) {
      errors.add(
        'Slot ${previous.$1 + 1} and slot ${current.$1 + 1} overlap '
        '(${previous.$2.label} and ${current.$2.label})',
      );
    }
  }

  return errors;
}

/// Page 67's messages, per field — each shown beside its own control rather
/// than as one toast that does not say what is wrong.
@immutable
class DraftErrors {
  const DraftErrors({
    this.fromDate,
    this.toDate,
    this.weekdays,
    this.slots = const {},
    this.sessionBreak,
    this.general = const [],
  });

  final String? fromDate;
  final String? toDate;
  final String? weekdays;

  /// Keyed by slot row index.
  final Map<int, String> slots;
  final String? sessionBreak;

  /// What belongs to the save as a whole — the slot count, an overlap.
  final List<String> general;

  bool get isEmpty =>
      fromDate == null &&
      toDate == null &&
      weekdays == null &&
      slots.isEmpty &&
      sessionBreak == null &&
      general.isEmpty;

  bool get isNotEmpty => !isEmpty;
}

/// Dart counts Monday 1 to Sunday 7; the API counts Sunday 0 to Saturday 6.
int apiWeekday(DateTime date) => date.weekday % 7;

/// Whole calendar days from [from] to [to], the clock discarded. Negative when
/// [to] is the earlier of the two.
int calendarDaysApart(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;
