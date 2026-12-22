import 'package:flutter/foundation.dart';

import '../../../core/dates/app_clock.dart';
import '../../../core/dates/app_date.dart';
import 'availability_month.dart';
import 'range_rules.dart';

/// How wide the range is — the only thing the three page-67 presets change.
///
/// Weekly, monthly and a single date are one payload at different widths
/// (client, 02-12-2026): the preset fills the To date in and the API never
/// learns which button was pressed.
enum RangePreset {
  weekly('Weekly'),
  monthly('Monthly'),
  custom('Custom');

  const RangePreset(this.label);

  final String label;
}

/// One unsaved time band. The saved form is `SlotBand`, which also carries the
/// API's printed strings; a draft prints its own with [formatClockMinutes].
@immutable
class DraftSlot {
  const DraftSlot({required this.startMinute, required this.endMinute});

  final int startMinute;
  final int endMinute;

  String get label => formatClockRangeMinutes(startMinute, endMinute);

  DraftSlot copyWith({int? startMinute, int? endMinute}) => DraftSlot(
    startMinute: startMinute ?? this.startMinute,
    endMinute: endMinute ?? this.endMinute,
  );

  Map<String, dynamic> toJson() => {
    'startMinute': startMinute,
    'endMinute': endMinute,
  };
}

/// What page 67 is about to save.
///
/// The judgement is `range_rules.dart` — this is the state and the wire form.
@immutable
class RangeDraft {
  const RangeDraft({
    this.fromDate,
    this.toDate,
    this.preset = RangePreset.weekly,
    this.weekdays = const {},
    this.slots = const [],
    this.sessionBreak,
  });

  final DateTime? fromDate;
  final DateTime? toDate;
  final RangePreset preset;

  /// 0 = Sunday to 6 = Saturday, the API's own numbering.
  final Set<int> weekdays;
  final List<DraftSlot> slots;

  /// The break between sessions as typed, in minutes. Null until the trainer
  /// edits it, so a save never writes back a value they did not touch.
  final String? sessionBreak;

  /// The break was edited and no hours were started: only the break is saved.
  /// A range save always adds hours, so it cannot carry this change alone.
  bool get isBreakOnly =>
      sessionBreak != null && weekdays.isEmpty && slots.isEmpty;

  RangeDraft copyWith({
    DateTime? fromDate,
    DateTime? toDate,
    RangePreset? preset,
    Set<int>? weekdays,
    List<DraftSlot>? slots,
    String? sessionBreak,
  }) => RangeDraft(
    fromDate: fromDate ?? this.fromDate,
    toDate: toDate ?? this.toDate,
    preset: preset ?? this.preset,
    weekdays: weekdays ?? this.weekdays,
    slots: slots ?? this.slots,
    sessionBreak: sessionBreak ?? this.sessionBreak,
  );

  /// The same draft with the break saved and no longer pending.
  RangeDraft withoutBreak() => RangeDraft(
    fromDate: fromDate,
    toDate: toDate,
    preset: preset,
    weekdays: weekdays,
    slots: slots,
  );

  /// Applies a preset: weekly is From + 6 days, monthly is From + 1 month - 1
  /// day, custom leaves the To date to the trainer.
  RangeDraft withPreset(RangePreset next) {
    if (next == RangePreset.custom || fromDate == null) {
      return copyWith(preset: next);
    }
    return copyWith(preset: next, toDate: toDateFor(next, fromDate!));
  }

  /// Moving the From date drags the To date with it under a preset. Under
  /// `custom` it only pulls a now-earlier To date along, so a range cannot
  /// silently invert under the trainer.
  RangeDraft withFromDate(DateTime date) => copyWith(
    fromDate: date,
    toDate: preset == RangePreset.custom
        ? (toDate != null && calendarDaysApart(date, toDate!) >= 0
              ? toDate
              : date)
        : toDateFor(preset, date),
  );

  static DateTime toDateFor(RangePreset preset, DateTime from) =>
      switch (preset) {
        RangePreset.weekly => from.add(const Duration(days: 6)),
        // Day 0 of the next month is the last day of this one, so this is
        // "a month, minus the day" without a month-length table.
        RangePreset.monthly => DateTime(
          from.year,
          from.month + 1,
          from.day - 1,
        ),
        RangePreset.custom => from,
      };

  /// Everything wrong with this draft, per field.
  DraftErrors errors({required RangeLimits limits, DateTime? today}) =>
      draftErrors(this, limits: limits, today: today);

  /// The request body. Dates go on the wire `dd-mm-yyyy` (hard rule 4).
  Map<String, dynamic> toBody() => {
    'fromDate': formatDdMmYyyy(fromDate!),
    'toDate': formatDdMmYyyy(toDate!),
    'weekdays': (weekdays.toList()..sort()),
    'slots': slots.map((slot) => slot.toJson()).toList(),
    if (sessionBreak case final minutes?) 'sessionGapMin': int.parse(minutes),
  };
}
