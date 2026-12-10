import 'package:flutter/foundation.dart';

/// One of the eight steps the API counts, straight off
/// `modules/instructor/profile-completion.ts`.
///
/// [key] is the API's own stable key — `photo`, `personal`, `address`,
/// `professional`, `categories`, `documents`, `bank`, `availability`. It is
/// what `completionStepRoute` maps to a screen, so it is never rewritten here.
/// [label] is the API's wording too: the ring, page 67's "still needed" list
/// and the registration message box all read one source, so they cannot
/// disagree about what a step is called.
@immutable
class CompletionStep {
  const CompletionStep({
    required this.key,
    required this.label,
    required this.done,
  });

  final String key;
  final String label;
  final bool done;
}

/// How much of the trainer's own profile is filled in — page 24's ring
/// (client, 02-12-2026).
///
/// **Not the approval pipeline.** `onboarding.progressPercent` measures
/// APPLIED → APPROVED and jumps in stage-sized steps; this counts fields, so
/// it only moves when the trainer fills something in. The API sends both and
/// the dashboard draws this one.
///
/// Every number here is the server's. Nothing is recomputed on the device: a
/// ring that disagreed with the list behind it would be worse than no ring.
@immutable
class ProfileCompletion {
  const ProfileCompletion({
    required this.percent,
    required this.completedSteps,
    required this.totalSteps,
    required this.steps,
    required this.nextStep,
  });

  final int percent;
  final int completedSteps;
  final int totalSteps;
  final List<CompletionStep> steps;

  /// The first unfinished step's [CompletionStep.key], or null at 100%.
  final String? nextStep;

  /// Nothing left to fill in — the card is not drawn at all.
  bool get isComplete => nextStep == null || percent >= 100;

  /// The label to print after "Next:". Empty when the key is one this build
  /// of the app does not know, which keeps an API that adds a ninth step from
  /// printing a blank row.
  String get nextStepLabel {
    final key = nextStep;
    if (key == null) return '';

    for (final step in steps) {
      if (step.key == key) return step.label;
    }
    return '';
  }
}
