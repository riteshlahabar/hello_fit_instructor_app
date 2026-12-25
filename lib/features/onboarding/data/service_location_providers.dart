import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/service_location.dart';

/// Page 18's service areas, over the five `/app/instructor/*` routes.
///
/// The Google key lives on the server, so the search is a call to our own API
/// like any other — the app never holds a key and never talks to Google
/// directly.
abstract interface class ServiceLocationRepository {
  /// The dropdown. `configured` is false while the server has no Google key,
  /// which is how the screen tells "no matches" from "not switched on yet".
  Future<ApiResult<PlaceSearchResult>> suggest(String query, String session);

  Future<ApiResult<List<ServiceLocation>>> list();

  /// Adds the tapped suggestion. Only the `placeId` goes up — the server
  /// re-reads the address from Google.
  Future<ApiResult<ServiceLocation>> add(String placeId, String session);

  Future<ApiResult<List<ServiceLocation>>> setBase(String id);

  Future<ApiResult<List<ServiceLocation>>> remove(String id);
}

/// What one search answered: the rows, and whether search is switched on.
class PlaceSearchResult {
  const PlaceSearchResult({required this.rows, required this.configured});

  final List<PlaceSuggestion> rows;
  final bool configured;
}

class ApiServiceLocationRepository implements ServiceLocationRepository {
  const ApiServiceLocationRepository(this._api);

  static const _base = '/app/instructor/service-locations';

  final ApiClient _api;

  @override
  Future<ApiResult<PlaceSearchResult>> suggest(
    String query,
    String session,
  ) async {
    final result = await _api.get<List<PlaceSuggestion>>(
      '/app/instructor/places/suggest',
      query: {'q': query, 'sessionToken': session},
      parse: (data) => switch (data) {
        final List<dynamic> rows =>
          rows
              .map((e) => PlaceSuggestion.fromJson(e as Map<String, dynamic>))
              .toList(growable: false),
        _ => const [],
      },
    );

    return switch (result) {
      ApiSuccess(:final data, :final meta) => ApiSuccess(
        PlaceSearchResult(
          rows: data,
          // Absent means configured: only the stand-in sends false.
          configured: meta?['configured'] as bool? ?? true,
        ),
      ),
      ApiFailure(
        :final code,
        :final message,
        :final details,
        :final statusCode,
      ) =>
        ApiFailure(
          code: code,
          message: message,
          details: details,
          statusCode: statusCode,
        ),
    };
  }

  @override
  Future<ApiResult<List<ServiceLocation>>> list() =>
      _api.get<List<ServiceLocation>>(_base, parse: ServiceLocation.listFrom);

  @override
  Future<ApiResult<ServiceLocation>> add(String placeId, String session) =>
      _api.post<ServiceLocation>(
        _base,
        body: {'placeId': placeId, 'sessionToken': session},
        parse: (data) => ServiceLocation.fromJson(data as Map<String, dynamic>),
      );

  @override
  Future<ApiResult<List<ServiceLocation>>> setBase(String id) =>
      _api.patch<List<ServiceLocation>>(
        '$_base/$id/base',
        parse: ServiceLocation.listFrom,
      );

  @override
  Future<ApiResult<List<ServiceLocation>>> remove(String id) =>
      _api.delete<List<ServiceLocation>>(
        '$_base/$id',
        parse: ServiceLocation.listFrom,
      );
}

final serviceLocationRepositoryProvider = Provider<ServiceLocationRepository>(
  (ref) => ApiServiceLocationRepository(ref.watch(apiClientProvider)),
);

/// The saved list, held for page 18 and for the Edit Profile screen that shows
/// the same areas. Every write answers with the whole list, because adding or
/// removing one row can move the base pill onto another.
class ServiceLocationController extends AsyncNotifier<List<ServiceLocation>> {
  ServiceLocationRepository get _repo =>
      ref.read(serviceLocationRepositoryProvider);

  @override
  Future<List<ServiceLocation>> build() => _read();

  Future<List<ServiceLocation>> _read() async => switch (await _repo.list()) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };

  Future<ApiResult<ServiceLocation>> add(String placeId, String session) async {
    final result = await _repo.add(placeId, session);
    if (result.isSuccess) await _reload();
    return result;
  }

  Future<ApiResult<List<ServiceLocation>>> setBase(String id) =>
      _write(() => _repo.setBase(id));

  Future<ApiResult<List<ServiceLocation>>> remove(String id) =>
      _write(() => _repo.remove(id));

  Future<ApiResult<List<ServiceLocation>>> _write(
    Future<ApiResult<List<ServiceLocation>>> Function() call,
  ) async {
    final result = await call();
    if (result case ApiSuccess(:final data)) state = AsyncData(data);
    return result;
  }

  Future<void> _reload() async {
    state = await AsyncValue.guard(_read);
  }
}

final serviceLocationControllerProvider =
    AsyncNotifierProvider<ServiceLocationController, List<ServiceLocation>>(
      ServiceLocationController.new,
      // A failed read shows its message and "Try again", no silent loop.
      retry: (_, _) => null,
    );
