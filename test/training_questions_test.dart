import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/training/presentation/widgets/training_question_card.dart';

import 'support/fake_training_repository.dart';
import 'support/training_harness.dart';

/// The questions themselves: every one answered, wrong ones marked, tried
/// again, and availability open after the pass.
void main() {
  testWidgets('an unanswered question is named and nothing is sent', (
    tester,
  ) async {
    final training = FakeTrainingRepository(key: {'a': true, 'b': false});
    await pumpTraining(tester, training);
    await openQuestions(tester);

    await tapOn(tester, choice(0, 'Yes'));
    await submitAnswers(tester);

    expect(find.text('Choose Yes or No'), findsOne);
    expect(training.submitted, isEmpty);
  });

  testWidgets('wrong marked, corrected, passed, availability open', (
    tester,
  ) async {
    final training = FakeTrainingRepository(key: {'a': true, 'b': false});
    await pumpTraining(tester, training);
    await openQuestions(tester);

    await tapOn(tester, choice(0, 'Yes'));
    await tapOn(tester, choice(1, 'Yes'));
    await submitAnswers(tester);

    const wrong = 'Wrong answer. Please try again.';
    expect(find.text(wrong), findsOne);
    expect(
      find.descendant(
        of: find.byType(TrainingQuestionCard).at(1),
        matching: find.text(wrong),
      ),
      findsOne,
    );

    await tapOn(tester, choice(1, 'No'));
    expect(find.text(wrong), findsNothing);
    await submitAnswers(tester);

    expect(training.submitted.last, {'a': true, 'b': false});
    expect(find.textContaining('completed on 24-12-2026'), findsOne);

    await tapOn(tester, find.textContaining('ADD AVAILABILITY'));
    expect(find.text(saveButton), findsOne);
    expect(find.text(lockedMessage), findsNothing);
  });

  testWidgets('a changed list is reloaded and keeps the answers given', (
    tester,
  ) async {
    final training = FakeTrainingRepository(key: {'a': true});
    await pumpTraining(tester, training);
    await openQuestions(tester);
    await tapOn(tester, choice(0, 'Yes'));

    training.key = {'a': true, 'b': false};
    await submitAnswers(tester);
    expect(find.text('The training questions have changed.'), findsOne);
    expect(find.byType(TrainingQuestionCard), findsNWidgets(2));

    await tapOn(tester, choice(1, 'No'));
    await submitAnswers(tester);
    expect(training.submitted.last, {'a': true, 'b': false});
    expect(find.textContaining('completed on'), findsOne);
  });

  testWidgets('on a short phone the first missing answer scrolls into view', (
    tester,
  ) async {
    final training = FakeTrainingRepository(
      key: {for (var i = 0; i < 12; i++) 'q$i': true},
    );
    await pumpTraining(tester, training, size: const Size(360, 640));
    await openQuestions(tester);
    await submitAnswers(tester);

    expect(find.text('Choose Yes or No'), findsNWidgets(12));
    final top = tester.getTopLeft(find.byType(TrainingQuestionCard).first).dy;
    expect(top, inInclusiveRange(0, 640));
  });
}
