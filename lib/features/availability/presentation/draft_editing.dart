import 'package:flutter/material.dart';

import '../domain/availability_month.dart';
import '../domain/range_draft.dart';

// The draft edits page 67 makes — each one takes the draft and answers the
// next one, so the screen keeps only `setState`. The two pickers answer null
// when the trainer dismisses them: the signal to leave the draft as it was.

/// From or To, through the platform date picker.
///
/// Bounded by the API's own today and its `maxRangeDays`: a handset clock is
/// not the authority on what day it is in Asia/Kolkata, and a date past the
/// cap would only come back refused.
Future<RangeDraft?> pickRangeDate(
  BuildContext context, {
  required RangeDraft draft,
  required AvailabilityMonth data,
  required bool isFrom,
}) async {
  final today = data.today ?? DateTime.now();
  final current = (isFrom ? draft.fromDate : draft.toDate) ?? today;

  final picked = await showDatePicker(
    context: context,
    initialDate: current.isBefore(today) ? today : current,
    firstDate: today,
    lastDate: today.add(Duration(days: data.limits.maxRangeDays)),
  );
  if (picked == null) return null;

  return isFrom ? draft.withFromDate(picked) : draft.copyWith(toDate: picked);
}

/// One end of one slot row, through the platform time picker.
///
/// The picker allows any minute; an off-step or out-of-window time is caught
/// by `range_rules.dart` and named against that row rather than silently
/// rounded, which would move hours a trainer thinks they set.
Future<RangeDraft?> pickSlotTime(
  BuildContext context, {
  required RangeDraft draft,
  required int index,
  required bool isStart,
}) async {
  final slot = draft.slots[index];
  final minute = isStart ? slot.startMinute : slot.endMinute;

  final picked = await showTimePicker(
    context: context,
    initialTime: TimeOfDay(hour: minute ~/ 60, minute: minute % 60),
    // AM/PM whatever the phone's own clock is set to (client, 15-12-2026).
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: false),
      child: child!,
    ),
  );
  if (picked == null) return null;

  final minutes = picked.hour * 60 + picked.minute;
  final slots = [...draft.slots];
  slots[index] = isStart
      ? slot.copyWith(startMinute: minutes)
      : slot.copyWith(endMinute: minutes);

  return draft.copyWith(slots: slots);
}

/// `+ Add slot`. 09:00–12:00 is the design's own sample row, clamped into the
/// window the API reports so a first press cannot produce a refusal.
RangeDraft withExtraSlot(RangeDraft draft, RangeLimits limits) {
  final start = 9 * 60 < limits.openMinute ? limits.openMinute : 9 * 60;
  final end = 12 * 60 > limits.closeMinute ? limits.closeMinute : 12 * 60;

  return draft.copyWith(
    slots: [
      ...draft.slots,
      DraftSlot(startMinute: start, endMinute: end),
    ],
  );
}

RangeDraft withoutSlot(RangeDraft draft, int index) =>
    draft.copyWith(slots: [...draft.slots]..removeAt(index));

RangeDraft withWeekdayToggled(RangeDraft draft, int weekday) {
  final weekdays = {...draft.weekdays};
  if (!weekdays.remove(weekday)) weekdays.add(weekday);
  return draft.copyWith(weekdays: weekdays);
}
