import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/trainer_rules.dart';

/// Reading and signing the Rules & Regulations on page 21.
abstract interface class TrainerRulesRepository {
  Future<ApiResult<TrainerRules>> load();

  /// [version] is the text the trainer had on screen; the API refuses an old
  /// one. Signing the same version twice keeps the first signature.
  Future<ApiResult<void>> sign({
    required String version,
    required Uint8List png,
  });
}

class ApiTrainerRulesRepository implements TrainerRulesRepository {
  const ApiTrainerRulesRepository(this._api);

  final ApiClient _api;

  @override
  Future<ApiResult<TrainerRules>> load() => _api.get(
    '/app/instructor/rules',
    parse: (data) => TrainerRules.fromJson(data as Map<String, dynamic>),
  );

  @override
  Future<ApiResult<void>> sign({
    required String version,
    required Uint8List png,
  }) => _api.upload(
    '/app/instructor/rules-signature',
    file: () async => MultipartFile.fromBytes(
      png,
      filename: 'signature.png',
      contentType: DioMediaType('image', 'png'),
    ),
    fields: {'rulesVersion': version},
  );
}

final trainerRulesRepositoryProvider = Provider<TrainerRulesRepository>(
  (ref) => ApiTrainerRulesRepository(ref.watch(apiClientProvider)),
);

/// The failure is thrown, not swallowed: without the text there is nothing to
/// sign, so the page has to say so and offer another try.
final trainerRulesProvider = FutureProvider.autoDispose<TrainerRules>((
  ref,
) async {
  final result = await ref.watch(trainerRulesRepositoryProvider).load();
  return switch (result) {
    ApiSuccess(:final data) => data,
    ApiFailure(:final message) => throw TrainerRulesUnavailable(message),
  };
}, retry: (_, _) => null);

class TrainerRulesUnavailable implements Exception {
  const TrainerRulesUnavailable(this.message);

  final String message;
}
