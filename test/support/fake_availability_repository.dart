import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/availability/domain/availability_models.dart';
import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/availability/domain/availability_repository.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';

import 'availability_draft.dart';

/// An empty month for the shell's Availability tab (10-12-2026), so pumping
/// the shell never reaches a real socket.
class FakeAvailabilityRepository implements AvailabilityRepository {
  const FakeAvailabilityRepository();

  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async =>
      ApiSuccess(
        AvailabilityMonth(
          month: month,
          ranges: const [],
          coveredDays: const {},
          blockedDays: const [],
          canEdit: true,
          today: testToday,
          limits: testLimits,
        ),
      );

  @override
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft) async =>
      const ApiFailure(code: 'UNUSED', message: 'not used');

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
