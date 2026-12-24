import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../domain/training_models.dart';

/// Talks to `/app/instructor/training`. No trainer id is sent: the API takes
/// the trainer from the token.
class ApiTrainingRepository implements TrainingRepository {
  const ApiTrainingRepository(this._api);

  static const _path = '/app/instructor/training';

  final ApiClient _api;

  @override
  Future<ApiResult<TrainingState>> load() => _api.get(
    _path,
    parse: (data) => TrainingState.fromJson(data as Map<String, dynamic>),
  );

  @override
  Future<ApiResult<TrainingResult>> submit(Map<String, bool> answers) =>
      _api.post(
        _path,
        body: {
          'answers': [
            for (final MapEntry(:key, :value) in answers.entries)
              {'questionId': key, 'answer': value},
          ],
        },
        parse: (data) => TrainingResult.fromJson(data as Map<String, dynamic>),
      );
}
