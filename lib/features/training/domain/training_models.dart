import '../../../core/network/api_result.dart';

/// One Yes/No question. The correct answer is never sent to the app.
class TrainingQuestion {
  const TrainingQuestion({required this.id, required this.question});

  factory TrainingQuestion.fromJson(Map<String, dynamic> json) =>
      TrainingQuestion(
        id: json['id'] as String,
        question: json['question'] as String,
      );

  final String id;
  final String question;
}

/// Where this trainer stands with the training.
class TrainingState {
  const TrainingState({
    this.required = false,
    this.completedAt,
    this.questions = const [],
  });

  factory TrainingState.fromJson(Map<String, dynamic> json) => TrainingState(
    required: json['required'] == true,
    completedAt: json['completedAt'] as String?,
    questions: [
      for (final row in (json['questions'] as List<dynamic>? ?? const []))
        TrainingQuestion.fromJson(row as Map<String, dynamic>),
    ],
  );

  /// Questions are waiting and availability is closed until they are passed.
  final bool required;

  /// `dd-mm-yyyy` as the API sent it; null until passed.
  final String? completedAt;

  final List<TrainingQuestion> questions;
}

/// One marked submission.
class TrainingResult {
  const TrainingResult({
    required this.passed,
    this.completedAt,
    this.wrongIds = const {},
  });

  factory TrainingResult.fromJson(Map<String, dynamic> json) => TrainingResult(
    passed: json['passed'] == true,
    completedAt: json['completedAt'] as String?,
    wrongIds: {
      for (final id in (json['wrongQuestionIds'] as List<dynamic>? ?? const []))
        id as String,
    },
  );

  final bool passed;
  final String? completedAt;
  final Set<String> wrongIds;
}

abstract interface class TrainingRepository {
  Future<ApiResult<TrainingState>> load();

  /// [answers] is question id -> Yes, for every question on the screen.
  Future<ApiResult<TrainingResult>> submit(Map<String, bool> answers);
}
