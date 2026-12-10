import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';

import 'support/availability_draft.dart';

/// Page 67's weekday and slot rules — the other half of the mirror of
/// `range.validator.ts`. The dates and presets are
/// `availability_draft_test.dart`.
void main() {
  final today = testToday;

  group('weekdays', () {
    test('none chosen is refused', () {
      final draft = draftOn(today, weekdays: const {});
      expect(
        draft.errors(limits: testLimits, today: today).weekdays,
        'Pick at least one day',
      );
    });

    test('a weekday that never falls inside the range is refused', () {
      // 07-12-2026 is a Monday; a one-day range cannot hold a Tuesday.
      final draft = draftOn(
        today,
        preset: RangePreset.custom,
        weekdays: const {2},
      );
      expect(
        draft.errors(limits: testLimits, today: today).weekdays,
        contains('None of the chosen days'),
      );
    });

    test('a full week holds every weekday', () {
      final draft = draftOn(today, weekdays: const {0, 1, 2, 3, 4, 5, 6});
      expect(draft.errors(limits: testLimits, today: today).weekdays, isNull);
    });
  });

  group('slots', () {
    test('no slot at all is refused', () {
      final draft = draftOn(today, slots: const []);
      expect(
        draft.errors(limits: testLimits, today: today).general,
        contains('Add at least one time slot'),
      );
    });

    test('an end at or before the start is refused', () {
      final draft = draftOn(
        today,
        slots: const [DraftSlot(startMinute: 12 * 60, endMinute: 9 * 60)],
      );
      expect(
        draft.errors(limits: testLimits, today: today).slots[0],
        contains('after the start time'),
      );
    });

    test('an off-step time is refused', () {
      final draft = draftOn(
        today,
        slots: const [DraftSlot(startMinute: 9 * 60 + 10, endMinute: 12 * 60)],
      );
      expect(
        draft.errors(limits: testLimits, today: today).slots[0],
        contains('30-minute steps'),
      );
    });

    test('outside the institute window is refused, in the API words', () {
      final draft = draftOn(
        today,
        slots: const [DraftSlot(startMinute: 4 * 60, endMinute: 6 * 60)],
      );
      expect(
        draft.errors(limits: testLimits, today: today).slots[0],
        contains('05:00 AM'),
      );
    });

    test('two slots of one save that overlap are refused', () {
      final draft = draftOn(
        today,
        slots: const [
          DraftSlot(startMinute: 9 * 60, endMinute: 12 * 60),
          DraftSlot(startMinute: 11 * 60, endMinute: 13 * 60),
        ],
      );
      expect(
        draft.errors(limits: testLimits, today: today).general.first,
        contains('overlap'),
      );
    });

    test('past the slot cap is refused', () {
      final draft = draftOn(
        today,
        slots: [
          for (var i = 0; i < 13; i += 1)
            DraftSlot(
              startMinute: 5 * 60 + i * 30,
              endMinute: 5 * 60 + i * 30 + 30,
            ),
        ],
      );
      expect(
        draft.errors(limits: testLimits, today: today).general,
        contains('A range may hold at most 12 time slots'),
      );
    });
  });
}
