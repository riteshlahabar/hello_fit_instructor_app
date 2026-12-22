import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/availability/data/availability_providers.dart';
import 'package:trainer_app/features/availability/domain/availability_models.dart';
import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/availability/domain/availability_repository.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';
import 'package:trainer_app/features/availability/presentation/availability_screen.dart';

import 'support/availability_draft.dart';
import 'support/refresh_harness.dart';

/// Page 67 on screen: that it draws what the month read says, that the form
/// appears only for an approved trainer, and that a save it knows is wrong
/// never reaches the API.
class _FakeRepository implements AvailabilityRepository {
  _FakeRepository({required this.canEdit, this.ranges = const []});

  final bool canEdit;
  final List<AvailabilityRange> ranges;
  int posts = 0;

  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async =>
      ApiSuccess(
        AvailabilityMonth(
          month: month,
          ranges: ranges,
          coveredDays: const {},
          blockedDays: const [],
          canEdit: canEdit,
          today: testToday,
          limits: testLimits,
          notice: ranges.isEmpty ? 'No availability set yet' : null,
        ),
      );

  @override
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft) async {
    posts += 1;
    return ApiSuccess(_range);
  }

  @override
  Future<ApiResult<void>> saveBreak(int minutes) async =>
      const ApiSuccess(null);

  @override
  Future<ApiResult<void>> deleteRange(String rangeId) async =>
      const ApiSuccess(null);

  @override
  Future<ApiResult<void>> deleteBlockedDay(String id) async =>
      const ApiSuccess(null);
}

final _range = AvailabilityRange(
  rangeId: 'r1',
  fromDate: DateTime(2026, 12, 7),
  toDate: DateTime(2026, 12, 13),
  weekdays: const [1],
  weekdayLabels: const ['Mon'],
  slots: const [
    SlotBand(
      startMinute: 540,
      endMinute: 720,
      startTime: '09:00 AM',
      endTime: '12:00 PM',
    ),
  ],
);

void main() {
  Future<_FakeRepository> pump(
    WidgetTester tester, {
    required bool canEdit,
    List<AvailabilityRange> ranges = const [],
  }) async {
    // A tall viewport, because the screen is a `ListView`: a row below the
    // fold is never built, and `find.text` cannot see what does not exist.
    tester.view.physicalSize = const Size(420, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repo = _FakeRepository(canEdit: canEdit, ranges: ranges);
    await pumpScreen(
      tester,
      const AvailabilityScreen(),
      overrides: [availabilityRepositoryProvider.overrideWithValue(repo)],
    );
    return repo;
  }

  testWidgets('an approved trainer gets the form', (tester) async {
    await pump(tester, canEdit: true);

    expect(find.text('Add availability'), findsOne);
    expect(find.text('SAVE AVAILABILITY'), findsOne);
    expect(find.text('No availability set yet'), findsOne);
  });

  testWidgets('a pending trainer gets the reason, not the form', (
    tester,
  ) async {
    await pump(tester, canEdit: false);

    expect(find.text('SAVE AVAILABILITY'), findsNothing);
    expect(
      find.textContaining('must be approved'),
      findsOne,
      reason: 'the read-only state should say why it is read-only',
    );
  });

  testWidgets('a saved range is drawn with its span and slots', (tester) async {
    await pump(tester, canEdit: true, ranges: [_range]);

    expect(find.text('Saved ranges'), findsOne);
    expect(find.text('07-12-2026 → 13-12-2026'), findsOne);
    expect(find.text('09:00 AM – 12:00 PM'), findsOne);
  });

  testWidgets('a save with no slot is refused before the API', (tester) async {
    final repo = await pump(tester, canEdit: true);

    // The seeded draft has the From/To dates but no weekday and no slot.
    await tester.tap(find.text('SAVE AVAILABILITY'));
    await tester.pumpAndSettle();

    expect(find.text('Pick at least one day'), findsOne);
    expect(find.text('Add at least one time slot'), findsOne);
    expect(repo.posts, 0, reason: 'a known-bad draft must not be posted');
  });

  testWidgets('a day and a slot make the draft postable', (tester) async {
    final repo = await pump(tester, canEdit: true);

    await tester.tap(find.text('Mo'));
    await tester.tap(find.text('+ Add slot'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('SAVE AVAILABILITY'));
    await tester.pumpAndSettle();

    expect(repo.posts, 1);
  });
}
