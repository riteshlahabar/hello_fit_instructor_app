import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/availability/data/availability_providers.dart';
import 'package:trainer_app/features/availability/domain/availability_models.dart';
import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';
import 'package:trainer_app/features/availability/presentation/availability_screen.dart';

import 'support/availability_draft.dart';
import 'support/fake_availability_repository.dart';
import 'support/refresh_harness.dart';

/// *Gap between slots* on page 67 (client, 22-12-2026, a list in the slots
/// card since 24-12-2026): the rule, and that the page's one save button sends
/// it — alone, or with new hours.
class _BreakRepository extends FakeAvailabilityRepository {
  _BreakRepository({this.saved = 15, this.canEdit = true});

  int? saved;
  final bool canEdit;
  final breaks = <int>[];
  final bodies = <Map<String, dynamic>>[];

  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async =>
      ApiSuccess(
        AvailabilityMonth(
          month: month,
          ranges: const [],
          coveredDays: const {},
          blockedDays: const [],
          canEdit: canEdit,
          today: testToday,
          limits: testLimits,
          sessionGapMin: saved,
        ),
      );

  @override
  Future<ApiResult<void>> saveBreak(int minutes) async {
    breaks.add(minutes);
    saved = minutes;
    return const ApiSuccess(null, message: 'Break between sessions saved');
  }

  @override
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft) async {
    bodies.add(draft.toBody());
    return const ApiFailure(code: 'STOP', message: 'kept for the assertion');
  }
}

const _label = 'Gap between slots (minutes) *';

void main() {
  group('the rule', () {
    String? errorOf(int? minutes) => draftOn(
      testToday,
    ).copyWith(sessionBreak: minutes).errors(limits: testLimits).sessionBreak;

    test('untouched, 0 and 120 are fine', () {
      expect(errorOf(null), isNull);
      expect(errorOf(0), isNull);
      expect(errorOf(120), isNull);
    });

    test('over the limit is named', () {
      expect(
        errorOf(121),
        'Gap between slots must be between 0 and 120 minutes',
      );
    });

    test('only an edited break goes on the wire', () {
      final draft = draftOn(testToday);
      expect(draft.toBody().containsKey('sessionGapMin'), isFalse);
      expect(draft.copyWith(sessionBreak: 0).toBody()['sessionGapMin'], 0);
    });
  });

  test('the month read carries the break and its limits', () {
    final month = AvailabilityMonth.fromJson(const {
      'sessionGapMin': 0,
      'limits': {'minSessionGapMin': 5, 'maxSessionGapMin': 60},
    }).withNotice('kept through the notice');

    expect(month.sessionGapMin, 0);
    expect(month.limits.minSessionGapMin, 5);
    expect(month.limits.maxSessionGapMin, 60);
  });

  group('on screen', () {
    Future<void> pump(WidgetTester tester, _BreakRepository repo) async {
      tester.view.physicalSize = const Size(420, 2600);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pumpScreen(
        tester,
        const AvailabilityScreen(),
        overrides: [availabilityRepositoryProvider.overrideWithValue(repo)],
      );
    }

    final list = find.byType(DropdownButton<int>);
    int? shown(WidgetTester tester) =>
        tester.widget<DropdownButton<int>>(list).value;
    List<int?> choices(WidgetTester tester) => [
      for (final item in tester.widget<DropdownButton<int>>(list).items!)
        item.value,
    ];

    Future<void> choose(WidgetTester tester, int minutes) async {
      await tester.tap(list);
      await tester.pumpAndSettle();
      await tester.tap(find.text('$minutes').last);
      await tester.pumpAndSettle();
    }

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('SAVE AVAILABILITY'));
      await tester.pumpAndSettle();
    }

    testWidgets('the break saves alone, without adding hours', (tester) async {
      final repo = _BreakRepository();
      await pump(tester, repo);
      expect(find.text(_label), findsOne);
      expect(shown(tester), 15);
      expect(choices(tester), [0, 15, 30, 45, 60]);

      await choose(tester, 30);
      await save(tester);

      expect(repo.breaks, [30]);
      expect(repo.bodies, isEmpty);
      expect(find.text('Gap between slots saved'), findsOne);
      expect(shown(tester), 30);

      // Saved is no longer pending: the next press is about hours again.
      await save(tester);
      expect(repo.breaks, [30]);
      expect(find.text('Pick at least one day'), findsOne);
    });

    testWidgets('a saved gap outside the list stays, and is not sent', (
      tester,
    ) async {
      final repo = _BreakRepository(saved: 20);
      await pump(tester, repo);
      expect(shown(tester), 20);
      expect(choices(tester), [0, 15, 20, 30, 45, 60]);

      await tester.tap(find.text('Mo'));
      await tester.tap(find.text('+ Add slot'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(repo.bodies.single.containsKey('sessionGapMin'), isFalse);
      expect(repo.breaks, isEmpty);
      expect(shown(tester), 20);
    });

    testWidgets('with new hours it goes in the one save', (tester) async {
      final repo = _BreakRepository();
      await pump(tester, repo);

      await choose(tester, 0);
      await tester.tap(find.text('Mo'));
      await tester.tap(find.text('+ Add slot'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(repo.breaks, isEmpty);
      expect(repo.bodies.single['sessionGapMin'], 0);
      expect(shown(tester), 0, reason: 'a refused save keeps the choice');
    });

    testWidgets('a pending trainer sees it read-only', (tester) async {
      await pump(tester, _BreakRepository(canEdit: false));

      expect(find.text(_label), findsOne);
      expect(shown(tester), 15);
      expect(tester.widget<DropdownButton<int>>(list).onChanged, isNull);
    });

    testWidgets('an older API without the field draws none', (tester) async {
      await pump(tester, _BreakRepository(saved: null));

      expect(find.text(_label), findsNothing);
      expect(find.text('SAVE AVAILABILITY'), findsOne);
    });
  });
}
