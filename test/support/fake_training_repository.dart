import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/training/domain/training_models.dart';

/// Marks answers the way the server does. By default there is nothing to
/// answer, so a test that pumps the shell gets the availability screen.
class FakeTrainingRepository implements TrainingRepository {
  FakeTrainingRepository({this.key = const {}, this.loadFailure});

  /// Question id -> correct answer. Change it to change the live list.
  Map<String, bool> key;
  ApiFailure<TrainingState>? loadFailure;
  String? completedAt;
  int loads = 0;
  final List<Map<String, bool>> submitted = [];

  @override
  Future<ApiResult<TrainingState>> load() async {
    loads++;
    if (loadFailure case final failure?) return failure;
    return ApiSuccess(
      TrainingState(
        required: completedAt == null && key.isNotEmpty,
        completedAt: completedAt,
        questions: [
          for (final id in key.keys)
            TrainingQuestion(id: id, question: 'Question $id?'),
        ],
      ),
    );
  }

  @override
  Future<ApiResult<TrainingResult>> submit(Map<String, bool> answers) async {
    submitted.add(answers);
    if (answers.length != key.length || !answers.keys.every(key.containsKey)) {
      return const ApiFailure(
        code: 'TRAINING_QUESTIONS_CHANGED',
        message: 'The training questions have changed.',
        statusCode: 409,
      );
    }
    final wrong = {
      for (final MapEntry(key: id, :value) in answers.entries)
        if (key[id] != value) id,
    };
    if (wrong.isNotEmpty) {
      return ApiSuccess(
        TrainingResult(passed: false, wrongIds: wrong),
        message: 'Some answers are wrong.',
      );
    }
    completedAt = '24-12-2026';
    return ApiSuccess(TrainingResult(passed: true, completedAt: completedAt));
  }
}
