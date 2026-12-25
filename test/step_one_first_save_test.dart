import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_client.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/auth/data/auth_providers.dart';
import 'package:trainer_app/features/onboarding/presentation/create_profile_screen.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'support/load_faults_harness.dart';
import 'support/wizard_harness.dart';

/// A new applicant, answered as the API does: no profile until `apply`, whose
/// reply has no date of birth or email — those follow in the PATCH.
class _FirstSave extends ApplicantRepository {
  String? appliedName;

  /// Refuses the PATCH after `apply`.
  bool patchFails = false;

  @override
  Future<ApiResult<InstructorProfile>> load() async =>
      const ApiFailure(code: ApiErrorCode.notAnApplicant, message: 'none');

  @override
  Future<ApiResult<InstructorProfile>> apply({
    required String name,
    String? gender,
    int? experienceYears,
  }) {
    appliedName = name;
    return super.load();
  }

  @override
  Future<ApiResult<InstructorProfile>> update(Map<String, dynamic> changes) =>
      patchFails ? Future.value(lost()) : super.update(changes);
}

class _NoServer extends Fake implements ApiClient {
  @override
  Future<bool> refreshSession() async => true;
}

void main() {
  Future<_FirstSave> fillAndSave(
    WidgetTester t, {
    bool patchFails = false,
  }) async {
    final repo = _FirstSave()..patchFails = patchFails;
    await pumpRouted(t, const CreateProfileScreen(), [
      profileRepositoryProvider.overrideWithValue(repo),
      apiClientProvider.overrideWithValue(_NoServer()),
    ]);

    await t.enterText(find.byType(TextField).at(0), 'Asha Patil');
    await t.enterText(find.byType(TextField).at(1), 'asha@example.com');
    await t.tap(find.text('DD-MM-YYYY'), warnIfMissed: false);
    await t.pumpAndSettle();
    await t.tap(find.text('OK'));
    await t.pumpAndSettle();
    await t.tap(find.byType(DropdownButton<String>));
    await t.pumpAndSettle();
    await t.tap(find.text('Female').last);
    await t.pumpAndSettle();
    await pressContinue(t);
    return repo;
  }

  void expectAllKept(String dob) {
    expect(find.widgetWithText(TextField, 'Asha Patil'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'asha@example.com'), findsOneWidget);
    expect(find.text(dob), findsOneWidget);
    expect(find.text('Female'), findsOneWidget);
  }

  testWidgets('going back after the first save, nothing typed is blank', (
    t,
  ) async {
    final repo = await fillAndSave(t);
    expect(find.text('NEXT personal'), findsOneWidget);
    expect(repo.appliedName, 'Asha Patil');
    expect(repo.saved.single['email'], 'asha@example.com');

    GoRouter.of(t.element(find.text('NEXT personal'))).pop();
    await t.pumpAndSettle();
    expectAllKept(repo.saved.single['dob'] as String);
  });

  testWidgets('a refused date and email stay typed for the next press', (
    t,
  ) async {
    final repo = await fillAndSave(t, patchFails: true);
    expect(find.text(offline), findsOneWidget);
    expect(repo.saved, isEmpty);

    repo.patchFails = false;
    await pressContinue(t);
    expect(find.text('NEXT personal'), findsOneWidget);
    expect(repo.saved.single['email'], 'asha@example.com');
    expect(repo.saved.single['name'], 'Asha Patil');
  });
}
