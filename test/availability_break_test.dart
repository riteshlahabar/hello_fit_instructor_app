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

/// *Break between sessions* on page 67 (client, 22-12-2026): the rule, and
/// that the page's one save button sends it — alone, or with new hours.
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

const _label = 'BREAK BETWEEN SESSIONS (MINUTES) *';

void main() {
  group('the rule', () {
    String? errorOf(String? typed) => draftOn(
      testToday,
    ).copyWith(sessionBreak: typed).errors(limits: testLimits).sessionBreak;

    test('untouched, 0 and 120 are fine', () {
      expect(errorOf(null), isNull);
      expect(errorOf('0'), isNull);
      expect(errorOf('120'), isNull);
    });

    test('empty and over the limit are named', () {
      expect(errorOf(''), 'Enter the break between sessions');
      expect(
        errorOf('121'),
        'Break between sessions must be between 0 and 120 minutes',
      );
    });

    test('only an edited break goes on the wire', () {
      final draft = draftOn(testToday);
      expect(draft.toBody().containsKey('sessionGapMin'), isFalse);
      expect(draft.copyWith(sessionBreak: '0').toBody()['sessionGapMin'], 0);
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

    Finder box(String text) => find.widgetWithText(TextField, text);

    Future<void> save(WidgetTester tester) async {
      await tester.tap(find.text('SAVE AVAILABILITY'));
      await tester.pumpAndSettle();
    }

    testWidgets('the break saves alone, without adding hours', (tester) async {
      final repo = _BreakRepository();
      await pump(tester, repo);
      expect(find.text(_label), findsOne);

      await tester.enterText(box('15'), '30');
      await save(tester);

      expect(repo.breaks, [30]);
      expect(repo.bodies, isEmpty);
      expect(find.text('Break between sessions saved'), findsOne);
      expect(box('30'), findsOne);

      // Saved is no longer pending: the next press is about hours again.
      await save(tester);
      expect(repo.breaks, [30]);
      expect(find.text('Pick at least one day'), findsOne);
    });

    testWidgets('a wrong break is named beside the field, not sent', (
      tester,
    ) async {
      final repo = _BreakRepository();
      await pump(tester, repo);

      await tester.enterText(box('15'), '500');
      await save(tester);

      expect(find.textContaining('between 0 and 120 minutes'), findsOne);
      expect(repo.breaks, isEmpty);
    });

    testWidgets('with new hours it goes in the one save', (tester) async {
      final repo = _BreakRepository();
      await pump(tester, repo);

      await tester.enterText(box('15'), '0');
      await tester.tap(find.text('Mo'));
      await tester.tap(find.text('+ Add slot'));
      await tester.pumpAndSettle();
      await save(tester);

      expect(repo.breaks, isEmpty);
      expect(repo.bodies.single['sessionGapMin'], 0);
      expect(box('0'), findsOne, reason: 'a refused save keeps what was typed');
    });

    testWidgets('a pending trainer sees it read-only', (tester) async {
      await pump(tester, _BreakRepository(canEdit: false));

      expect(find.text(_label), findsOne);
      expect(tester.widget<TextField>(box('15')).enabled, isFalse);
    });

    testWidgets('an older API without the field draws none', (tester) async {
      await pump(tester, _BreakRepository(saved: null));

      expect(find.text(_label), findsNothing);
      expect(find.text('SAVE AVAILABILITY'), findsOne);
    });
  });
}
