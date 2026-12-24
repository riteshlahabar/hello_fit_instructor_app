import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';

import 'support/fake_training_repository.dart';
import 'support/refresh_harness.dart';
import 'support/training_harness.dart';

/// The training step (client, 24-12-2026): page 67 stays closed for an
/// approved trainer who still owes the training.
void main() {
  testWidgets('an untrained trainer sees the message, not the form', (
    tester,
  ) async {
    await pumpTraining(tester, FakeTrainingRepository(key: {'a': true}));

    expect(find.text(lockedMessage), findsOne);
    expect(find.text(saveButton), findsNothing);
  });

  testWidgets('no questions, or already completed: the form', (tester) async {
    await pumpTraining(tester, FakeTrainingRepository());
    expect(find.text(saveButton), findsOne);
    expect(find.text(lockedMessage), findsNothing);
  });

  testWidgets('an unapproved trainer is never asked for training', (
    tester,
  ) async {
    final training = FakeTrainingRepository(key: {'a': true});
    await pumpTraining(tester, training, canEdit: false);

    expect(find.textContaining('must be approved'), findsOne);
    expect(training.loads, 0);
  });

  testWidgets('a server without the route leaves availability as it was', (
    tester,
  ) async {
    await pumpTraining(
      tester,
      FakeTrainingRepository(
        loadFailure: const ApiFailure(
          code: 'NOT_FOUND',
          message: 'Cannot GET',
          statusCode: 404,
        ),
      ),
    );
    expect(find.text(saveButton), findsOne);
  });

  testWidgets('a failed read says so, and a pull tries again', (tester) async {
    final training = FakeTrainingRepository(
      key: {'a': true},
      loadFailure: const ApiFailure(code: 'NETWORK_ERROR', message: 'Offline'),
    );
    await pumpTraining(tester, training, size: const Size(420, 900));
    expect(find.text('Offline'), findsOne);
    expect(find.text(saveButton), findsNothing);

    training.loadFailure = null;
    await pullDown(tester);
    expect(find.text(lockedMessage), findsOne);
  });

  testWidgets('a question added while the app is open closes it on a pull', (
    tester,
  ) async {
    final training = FakeTrainingRepository();
    await pumpTraining(tester, training, size: const Size(420, 900));
    expect(find.text(lockedMessage), findsNothing);

    training.key = {'a': true};
    await pullDown(tester);
    expect(find.text(lockedMessage), findsOne);
  });
}
