import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/instructor_offering.dart';

/// `GET` / `PUT /app/instructor/services` — which services the trainer says
/// they deliver (client, 26-11-2026).
///
/// Its own feature folder rather than part of `profile/`: these are rows in
/// `instructor_services`, not columns on the profile, and the write goes
/// through its own route with its own approval rule.
abstract class OfferingsRepository {
  Future<ApiResult<List<InstructorOffering>>> load();

  /// **The list is the whole set** — an id left out is withdrawn.
  Future<ApiResult<List<InstructorOffering>>> save(List<String> serviceIds);
}

class ApiOfferingsRepository implements OfferingsRepository {
  const ApiOfferingsRepository(this._api);

  final ApiClient _api;

  static List<InstructorOffering> _parse(dynamic data) => switch (data) {
    final List<dynamic> list =>
      list
          .map((e) => InstructorOffering.fromJson(e as Map<String, dynamic>))
          .toList(),
    _ => const [],
  };

  @override
  Future<ApiResult<List<InstructorOffering>>> load() =>
      _api.get('/app/instructor/services', parse: _parse);

  @override
  Future<ApiResult<List<InstructorOffering>>> save(List<String> serviceIds) =>
      _api.put(
        '/app/instructor/services',
        body: {'serviceIds': serviceIds},
        parse: _parse,
      );
}

final offeringsRepositoryProvider = Provider<OfferingsRepository>(
  (ref) => ApiOfferingsRepository(ref.watch(apiClientProvider)),
);

/// The trainer's current claims. Empty is the normal state for an applicant
/// who has not reached page 15 yet, and a failure is empty too — the screen
/// shows the catalogue regardless, so a failed prefill must not blank it.
class OfferingsController extends AsyncNotifier<List<InstructorOffering>> {
  OfferingsRepository get _repo => ref.read(offeringsRepositoryProvider);

  @override
  Future<List<InstructorOffering>> build() async =>
      (await _repo.load()).valueOrNull ?? const [];

  Future<ApiResult<List<InstructorOffering>>> save(
    List<String> serviceIds,
  ) async {
    final result = await _repo.save(serviceIds);
    if (result case ApiSuccess(:final data)) {
      state = AsyncData(data);
    }
    return result;
  }
}

final offeringsControllerProvider =
    AsyncNotifierProvider<OfferingsController, List<InstructorOffering>>(
      OfferingsController.new,
    );
