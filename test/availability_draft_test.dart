import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';

import 'support/availability_draft.dart';

/// Page 67's range half — the presets and the dates, mirroring the API's
/// `range.validator.ts`. The weekday and slot rules are
/// `availability_slots_test.dart`. Pure: none of this needs a server.
void main() {
  final today = testToday;

  group('presets fill the To date', () {
    test('weekly is From + 6 days', () {
      expect(draftOn(today).toDate, DateTime(2026, 12, 13));
    });

    test('monthly is From + 1 month - 1 day', () {
      expect(
        draftOn(today, preset: RangePreset.monthly).toDate,
        DateTime(2027, 1, 6),
      );
    });

    test('custom keeps From = To, so one date is sayable', () {
      final draft = draftOn(today, preset: RangePreset.custom);
      expect(draft.toDate, today);
      expect(draft.errors(limits: testLimits, today: today).isEmpty, isTrue);
    });

    test('moving From under custom keeps a later To date', () {
      final draft = draftOn(today, preset: RangePreset.custom)
          .copyWith(toDate: DateTime(2026, 12, 20))
          .withFromDate(DateTime(2026, 12, 10));
      expect(draft.toDate, DateTime(2026, 12, 20));
    });

    test('moving From past the To date drags it along', () {
      final draft = draftOn(today, preset: RangePreset.custom)
          .copyWith(toDate: DateTime(2026, 12, 9))
          .withFromDate(DateTime(2026, 12, 15));
      expect(draft.toDate, DateTime(2026, 12, 15));
    });
  });

  group('a draft that should save', () {
    test('passes with one weekday and one slot', () {
      expect(
        draftOn(today).errors(limits: testLimits, today: today).isEmpty,
        isTrue,
      );
    });

    test('passes with two slots that do not touch', () {
      final draft = draftOn(
        today,
        slots: const [
          DraftSlot(startMinute: 9 * 60, endMinute: 12 * 60),
          DraftSlot(startMinute: 17 * 60, endMinute: 20 * 60),
        ],
      );
      expect(draft.errors(limits: testLimits, today: today).isEmpty, isTrue);
    });
  });

  group('dates', () {
    test('a From date in the past is refused, with today named', () {
      final errors = draftOn(
        DateTime(2026, 12, 1),
      ).errors(limits: testLimits, today: today);
      expect(errors.fromDate, contains('07-12-2026'));
    });

    test('To before From is refused', () {
      final draft = draftOn(
        today,
        preset: RangePreset.custom,
      ).copyWith(toDate: DateTime(2026, 12, 3));
      expect(
        draft.errors(limits: testLimits, today: today).toDate,
        'To date cannot be before From date',
      );
    });

    test('a typod year is caught by the day cap', () {
      final draft = draftOn(
        today,
        preset: RangePreset.custom,
      ).copyWith(toDate: DateTime(2206, 12, 7));
      expect(
        draft.errors(limits: testLimits, today: today).toDate,
        contains('730 days'),
      );
    });
  });

  group('the wire', () {
    test('dates go dd-mm-yyyy and weekdays go sorted', () {
      final body = draftOn(today, weekdays: const {3, 1}).toBody();
      expect(body['fromDate'], '07-12-2026');
      expect(body['toDate'], '13-12-2026');
      expect(body['weekdays'], [1, 3]);
      expect(body['slots'], [
        {'startMinute': 540, 'endMinute': 720},
      ]);
    });
  });
}
