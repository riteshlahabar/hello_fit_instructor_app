import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/availability/data/availability_providers.dart';
import 'package:trainer_app/features/availability/domain/availability_models.dart';
import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';
import 'package:trainer_app/features/availability/domain/slot_gap.dart';
import 'package:trainer_app/features/availability/presentation/availability_screen.dart';

import 'support/availability_draft.dart';
import 'support/fake_availability_repository.dart';
import 'support/refresh_harness.dart';

/// The visible gap between slots (client, 24-12-2026): where `+ Add slot`
/// puts a row, which rows are warned about, and that a warning never blocks.
class _Repository extends FakeAvailabilityRepository {
  _Repository({this.gap = 15});

  final int gap;
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async =>
      ApiSuccess(
        AvailabilityMonth(
          month: month,
          ranges: [
            AvailabilityRange(
              rangeId: 'r1',
              fromDate: testToday,
              toDate: testToday,
              weekdays: const [1],
              weekdayLabels: const ['Mon'],
              slots: const [],
            ),
          ],
          coveredDays: const {},
          blockedDays: const [],
          canEdit: true,
          today: testToday,
          limits: testLimits,
          sessionGapMin: gap,
        ),
      );

  @override
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft) async {
    bodies.add(draft.toBody());
    return const ApiFailure(code: 'STOP', message: 'kept for the assertion');
  }
}

DraftSlot _slot(int start, int end) =>
    DraftSlot(startMinute: start, endMinute: end);

void main() {
  group('+ Add slot', () {
    NextSlot next(
      List<DraftSlot> slots, {
      int gap = 15,
      RangeLimits limits = testLimits,
    }) => nextSlot(draftOn(testToday, slots: slots), limits, gap);

    test('the first keeps 09:00-12:00', () {
      expect(next(const []).slot?.label, '09:00 AM – 12:00 PM');
    });

    test('12:00-13:00 is followed by 13:15-14:15', () {
      expect(next([_slot(720, 780)]).slot?.label, '01:15 PM – 02:15 PM');
      expect(
        next([_slot(720, 780)], gap: 0).slot?.label,
        '01:00 PM – 02:00 PM',
      );
    });

    test('a gap off the step starts on the next step', () {
      expect(next([_slot(720, 780)], gap: 20).slot?.startMinute, 810);
    });

    test('a row already standing there is passed', () {
      final slot = next([_slot(795, 855), _slot(720, 780)]).slot;
      expect(slot?.startMinute, 870);
    });

    test('ending at closing time is fine, past it is not added', () {
      expect(next([_slot(1185, 1245)]).slot?.endMinute, 1320);

      final late = next([_slot(1200, 1260)]);
      expect(late.slot, isNull);
      expect(late.problem, contains('closing time (10:00 PM)'));
    });

    test('a wrong last row is named, not copied', () {
      final wrong = next([_slot(780, 720)]);
      expect(wrong.slot, isNull);
      expect(wrong.problem, startsWith('Slot 1: The end time'));
    });
  });

  test('neighbours closer than the gap are marked, an overlap is not', () {
    final noon = _slot(720, 780);

    expect(closeSlotRows([noon, _slot(780, 840)], 15), {1});
    expect(closeSlotRows([_slot(780, 840), noon], 15), {1});
    expect(closeSlotRows([noon, _slot(795, 855)], 15), isEmpty);
    expect(closeSlotRows([noon, _slot(795, 855)], 30), {1});
    expect(closeSlotRows([noon, _slot(780, 840)], 0), isEmpty);
    expect(closeSlotRows([noon, _slot(750, 840)], 15), isEmpty);
  });

  test('the choices stay inside the limits the server sends', () {
    expect(gapChoices(15, testLimits), [0, 15, 30, 45, 60]);
    expect(gapChoices(20, testLimits), [0, 15, 20, 30, 45, 60]);
    expect(gapChoices(15, const RangeLimits(maxSessionGapMin: 30)), [
      0,
      15,
      30,
    ]);
  });

  test('the step is the one the server sends', () {
    RangeLimits limits(int step) => RangeLimits.fromJson({'stepMinutes': step});
    final draft = draftOn(testToday, slots: [_slot(795, 855)]);

    expect(draft.errors(limits: limits(15)).slots, isEmpty);
    expect(draft.errors(limits: limits(30)).slots, isNotEmpty);
  });

  group('on screen', () {
    Future<_Repository> pump(WidgetTester tester, {int gap = 15}) async {
      tester.view.physicalSize = const Size(420, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final repo = _Repository(gap: gap);
      await pumpScreen(
        tester,
        const AvailabilityScreen(),
        overrides: [availabilityRepositoryProvider.overrideWithValue(repo)],
      );
      return repo;
    }

    Future<void> tap(WidgetTester tester, String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    testWidgets('a wider gap warns under the slots and still saves', (
      tester,
    ) async {
      final repo = await pump(tester);
      expect(find.text('Gap between slots: 15 min'), findsOne);

      await tap(tester, 'Mo');
      await tap(tester, '+ Add slot');
      await tap(tester, '+ Add slot');
      expect(find.text('12:15 PM'), findsOne);
      expect(find.text('03:15 PM'), findsOne);
      expect(find.textContaining('Less than'), findsNothing);

      await tester.tap(find.byType(DropdownButton<int>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('30').last);
      await tester.pumpAndSettle();
      expect(
        find.text(
          'Less than 30 min between these slots. If one is booked, the other '
          'will not be offered.',
        ),
        findsOne,
      );

      await tap(tester, 'SAVE AVAILABILITY');
      expect(repo.bodies.single['slots'], hasLength(2));
      expect(repo.bodies.single['sessionGapMin'], 30);
    });

    testWidgets('no room before closing time says so and adds nothing', (
      tester,
    ) async {
      await pump(tester);

      // 09:00-12:00, 12:15-15:15, 15:30-18:30, 18:45-21:45, then no room.
      for (var i = 0; i < 5; i += 1) {
        await tap(tester, '+ Add slot');
      }
      expect(find.byTooltip('Remove slot 4'), findsOne);
      expect(find.byTooltip('Remove slot 5'), findsNothing);
      expect(find.textContaining('closing time (10:00 PM)'), findsOne);

      await tester.tap(find.byTooltip('Remove slot 4'));
      await tester.pumpAndSettle();
      expect(find.textContaining('closing time'), findsNothing);
    });
  });
}
