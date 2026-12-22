import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/state/ui_state.dart';
import '../../auth/data/auth_providers.dart';
import '../../dashboard/data/dashboard_providers.dart';
import '../domain/availability_models.dart';
import '../domain/availability_month.dart';
import '../domain/availability_repository.dart';
import '../domain/range_draft.dart';
import 'api_availability_repository.dart';

final availabilityRepositoryProvider = Provider<AvailabilityRepository>(
  (ref) => ApiAvailabilityRepository(ref.watch(apiClientProvider)),
);

/// Which month page 67 is showing, as its first day. The month bar sets it and
/// [availabilityControllerProvider] re-reads, so a month change is one write.
final availabilityMonthProvider = NotifierProvider<UiState<DateTime>, DateTime>(
  () => UiState(firstOfMonth(DateTime.now())),
);

/// `mm-yyyy` — the API's month parameter, day part dropped (hard rule 4).
String monthParam(DateTime month) =>
    '${month.month.toString().padLeft(2, '0')}-${month.year}';

DateTime firstOfMonth(DateTime date) => DateTime(date.year, date.month);

/// Page 67's month, and the four writes it can make.
///
/// Every write re-reads the month rather than patching state by hand: a saved
/// range becomes `weekdays x slots` rows on the server, and the covered days
/// the calendar draws are computed there — the same rule the customer's slot
/// grid applies. Guessing them here is how the two would drift.
class AvailabilityController extends AsyncNotifier<AvailabilityMonth> {
  AvailabilityRepository get _repo => ref.read(availabilityRepositoryProvider);

  @override
  Future<AvailabilityMonth> build() =>
      _load(ref.watch(availabilityMonthProvider));

  Future<AvailabilityMonth> _load(DateTime month) async {
    final result = await _repo.loadMonth(monthParam(month));

    return switch (result) {
      ApiSuccess(:final data) => data,
      ApiFailure(:final message) => throw Exception(message),
    };
  }

  /// Adds a range. **Never a replace** — hours set weeks earlier stay.
  Future<ApiResult<AvailabilityRange>> save(RangeDraft draft) async {
    final result = await _repo.createRange(draft);
    if (result.isSuccess) await _reread();
    return result;
  }

  /// The break between sessions alone; the saved hours stay as they are.
  Future<ApiResult<void>> saveBreak(int minutes) async {
    final result = await _repo.saveBreak(minutes);
    if (result.isSuccess) await _reread();
    return result;
  }

  Future<ApiResult<void>> deleteRange(String rangeId) async {
    final result = await _repo.deleteRange(rangeId);
    if (result.isSuccess) await _reread();
    return result;
  }

  Future<ApiResult<void>> unblock(String id) async {
    final result = await _repo.deleteBlockedDay(id);
    if (result.isSuccess) await _reread();
    return result;
  }

  Future<void> refresh() => _reread();

  /// Re-reads the month, and drops the dashboard with it: the completion ring
  /// counts `availability` as a step, so a first saved range moves it from
  /// unfinished to done and Home would otherwise still say it is owed.
  ///
  /// `_load` and not `build`: a `ref.watch` outside the build phase is not
  /// allowed, so the month is `read` here and watched only in [build].
  Future<void> _reread() async {
    final month = ref.read(availabilityMonthProvider);
    state = await AsyncValue.guard(() => _load(month));
    ref.invalidate(dashboardSummaryProvider);
  }
}

final availabilityControllerProvider =
    AsyncNotifierProvider<AvailabilityController, AvailabilityMonth>(
      AvailabilityController.new,
    );
