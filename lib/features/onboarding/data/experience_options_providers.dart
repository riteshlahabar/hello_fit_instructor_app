import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/experience_option.dart';

/// The four experience options page 14 draws (client, 02-12-2026).
///
/// A read of its own rather than a field on the profile: the list is a
/// **setting**, not anything about the caller, which is why the server gave it
/// its own route. Same shape as `catalogRepositoryProvider` — the interface is
/// here with its one implementation because there is exactly one route behind
/// it and nothing else in the app reads it.
///
/// The route allows a CUSTOMER token as well as an INSTRUCTOR one, because the
/// wizard runs before the INSTRUCTOR role exists — so the call needs the
/// session token and must not skip auth.
abstract interface class ExperienceOptionsRepository {
  Future<ApiResult<List<ExperienceOption>>> list();
}

class ApiExperienceOptionsRepository implements ExperienceOptionsRepository {
  const ApiExperienceOptionsRepository(this._api);

  final ApiClient _api;

  @override
  Future<ApiResult<List<ExperienceOption>>> list() =>
      _api.get<List<ExperienceOption>>(
        '/app/instructor/experience-options',
        parse: (data) => switch (data) {
          final List<dynamic> list =>
            list
                .map(
                  (e) => ExperienceOption.fromJson(e as Map<String, dynamic>),
                )
                .toList(growable: false),
          _ => const [],
        },
      );
}

final experienceOptionsRepositoryProvider =
    Provider<ExperienceOptionsRepository>(
      (ref) => ApiExperienceOptionsRepository(ref.watch(apiClientProvider)),
    );

/// Read once per page-14 open. The failure is surfaced on the radio rather
/// than swallowed: with no options there is nothing to pick, and the pick is
/// what decides which certificates the applicant has to upload.
final experienceOptionsProvider = FutureProvider<List<ExperienceOption>>((
  ref,
) async {
  final result = await ref.watch(experienceOptionsRepositoryProvider).list();
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw Exception(message),
  };
});
