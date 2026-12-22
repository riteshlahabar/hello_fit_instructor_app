import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../domain/availability_models.dart';
import '../domain/availability_month.dart';
import '../domain/availability_repository.dart';
import '../domain/range_draft.dart';

/// Talks to `/app/instructor/availability`.
///
/// No instructor id is sent on any path — the API resolves the caller from the
/// token, which is what stops one trainer rewriting another's schedule.
class ApiAvailabilityRepository implements AvailabilityRepository {
  const ApiAvailabilityRepository(this._api);

  static const _path = '/app/instructor/availability';

  final ApiClient _api;

  /// The envelope's `message` is folded onto the model: the empty month's
  /// reason — *"No availability set yet …"* — is the API's own words, and the
  /// screen should print those rather than keep a second copy.
  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async {
    final result = await _api.get(
      _path,
      query: {'month': month},
      parse: (data) => AvailabilityMonth.fromJson(data as Map<String, dynamic>),
    );

    return switch (result) {
      ApiSuccess(:final data, :final message, :final meta) => ApiSuccess(
        data.withNotice(message),
        message: message,
        meta: meta,
      ),
      final ApiFailure<AvailabilityMonth> failure => failure,
    };
  }

  @override
  Future<ApiResult<AvailabilityRange>> createRange(RangeDraft draft) =>
      _api.post(
        '$_path/ranges',
        body: draft.toBody(),
        parse: (data) =>
            AvailabilityRange.fromJson(data as Map<String, dynamic>),
      );

  @override
  Future<ApiResult<void>> saveBreak(int minutes) =>
      _api.patch(_path, body: {'sessionGapMin': minutes});

  @override
  Future<ApiResult<void>> deleteRange(String rangeId) =>
      _api.delete('$_path/ranges/$rangeId');

  @override
  Future<ApiResult<void>> deleteBlockedDay(String id) =>
      _api.delete('$_path/overrides/$id');
}
