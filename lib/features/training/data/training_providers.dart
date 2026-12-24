import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../auth/data/auth_providers.dart';
import '../domain/training_models.dart';
import 'api_training_repository.dart';

final trainingRepositoryProvider = Provider<TrainingRepository>(
  (ref) => ApiTrainingRepository(ref.watch(apiClientProvider)),
);

class TrainingController extends AsyncNotifier<TrainingState> {
  TrainingRepository get _repo => ref.read(trainingRepositoryProvider);

  @override
  Future<TrainingState> build() async {
    // Another trainer signing in on this handset starts from their own state.
    ref.watch(authControllerProvider.select((auth) => auth is AuthSignedIn));

    return switch (await _repo.load()) {
      ApiSuccess(:final data) => data,
      // Not approved (403), or a server without this route (404): nothing to
      // answer here, and the availability screen says why it is closed.
      ApiFailure(statusCode: 403 || 404) => const TrainingState(),
      ApiFailure(:final message) => throw Exception(message),
    };
  }

  /// A pass opens availability at once. A changed list is read again before
  /// the refusal is handed back, so the screen already shows the new questions.
  Future<ApiResult<TrainingResult>> submit(Map<String, bool> answers) async {
    final result = await _repo.submit(answers);

    switch (result) {
      case ApiSuccess(:final data) when data.passed:
        state = AsyncData(TrainingState(completedAt: data.completedAt));
      case ApiFailure(code: ApiErrorCode.trainingQuestionsChanged):
        await refresh();
      default:
        break;
    }
    return result;
  }

  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The failure is in the state; the screen prints it.
    }
  }
}

final trainingControllerProvider =
    AsyncNotifierProvider<TrainingController, TrainingState>(
      TrainingController.new,
      // A failed read shows its message and waits for a pull, no silent loop.
      retry: (_, _) => null,
    );
