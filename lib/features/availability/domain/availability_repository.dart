import '../../../core/network/api_result.dart';
import 'availability_models.dart';
import 'availability_month.dart';
import 'range_draft.dart';

/// Page 67's five routes, one method each. Nothing above this layer knows a
/// path or an HTTP verb.
abstract interface class AvailabilityRepository {
  /// `GET /app/instructor/availability?month=mm-yyyy`. Answers at any
  /// onboarding stage; `canEdit` says whether a write would be allowed.
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month);

  /// `POST /app/instructor/availability/ranges` — **adds** a range. Never a
  /// replace: a save must not wipe hours set weeks earlier (client,
  /// 02-12-2026).
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft);

  /// `PATCH /app/instructor/availability` — the break between sessions alone,
  /// in minutes. The saved hours stay as they are.
  Future<ApiResult<void>> saveBreak(int minutes);

  /// `DELETE /app/instructor/availability/ranges/:rangeId` — drops that range
  /// whole, every weekday and slot row it wrote.
  Future<ApiResult<void>> deleteRange(String rangeId);

  /// `DELETE /app/instructor/availability/overrides/:id` — unblocks one date.
  Future<ApiResult<void>> deleteBlockedDay(String id);
}
