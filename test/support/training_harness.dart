import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/app/profile_routes.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/availability/data/availability_providers.dart';
import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/training/data/training_providers.dart';
import 'package:trainer_app/features/training/presentation/widgets/training_question_card.dart';

import 'availability_draft.dart';
import 'fake_availability_repository.dart';
import 'fake_training_repository.dart';

class _Availability extends FakeAvailabilityRepository {
  const _Availability({required this.canEdit});

  final bool canEdit;

  @override
  Future<ApiResult<AvailabilityMonth>> loadMonth(String month) async =>
      ApiSuccess(
        AvailabilityMonth(
          month: month,
          ranges: const [],
          coveredDays: const {},
          blockedDays: const [],
          canEdit: canEdit,
          today: testToday,
          limits: testLimits,
        ),
      );
}

const lockedMessage = 'Complete your training to add your availability.';
const saveButton = 'SAVE AVAILABILITY';

/// Opens page 67 through the real routes, with [training] behind the gate.
Future<void> pumpTraining(
  WidgetTester tester,
  FakeTrainingRepository training, {
  bool canEdit = true,
  Size size = const Size(420, 2600),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        availabilityRepositoryProvider.overrideWithValue(
          _Availability(canEdit: canEdit),
        ),
        trainingRepositoryProvider.overrideWithValue(training),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: GoRouter(
          initialLocation: '/profile/availability',
          routes: profileRoutes,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

/// Scrolls to, taps and settles.
Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// The Yes or No of the nth question.
Finder choice(int index, String label) => find.descendant(
  of: find.byType(TrainingQuestionCard).at(index),
  matching: find.text(label),
);

Future<void> openQuestions(WidgetTester tester) =>
    tapOn(tester, find.textContaining('START TRAINING'));

Future<void> submitAnswers(WidgetTester tester) =>
    tapOn(tester, find.text('SUBMIT ANSWERS'));
