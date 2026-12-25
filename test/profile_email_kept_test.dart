import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/onboarding/data/service_location_providers.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';
import 'package:trainer_app/features/profile/presentation/edit_profile_screen.dart';

import 'support/fake_profile_repository.dart';
import 'support/load_faults_harness.dart';

/// Answers a write as the API does: no email, no mobile, no documents.
class _BareReplies extends FakeProfileRepository {
  _BareReplies() : super(mobile: '9800000001');

  bool refuse = false;

  ApiResult<InstructorProfile> get _reply => refuse
      ? lost()
      : ApiSuccess(InstructorProfile.fromJson(const {'name': 'Tejas J'}));

  @override
  Future<ApiResult<InstructorProfile>> update(
    Map<String, dynamic> changes,
  ) async => _reply;

  @override
  Future<ApiResult<InstructorProfile>> submitForReview() async => _reply;
}

/// A write's reply has no email, which is not the same as having none.
void main() {
  const onFile = 'tejas@example.com';

  Future<(_BareReplies, ProviderContainer)> held() async {
    final repo = _BareReplies();
    final container = ProviderContainer(
      overrides: [
        profileRepositoryProvider.overrideWithValue(repo),
        serviceLocationRepositoryProvider.overrideWithValue(
          FlakyAreas(const [], down: false),
        ),
      ],
    );
    addTearDown(container.dispose);
    container.listen(profileControllerProvider, (_, _) {});
    await container.read(profileControllerProvider.future);
    return (repo, container);
  }

  InstructorProfile? now(ProviderContainer container) =>
      container.read(profileControllerProvider).value;

  test('a save that does not touch the email keeps it', () async {
    final (_, container) = await held();
    await container.read(profileControllerProvider.notifier).save({
      'name': 'Tejas J',
    });

    expect(now(container)?.name, 'Tejas J');
    expect(now(container)?.email, onFile);
    expect(now(container)?.mobile, '9800000001');
  });

  test('submitting for review keeps it too', () async {
    final (_, container) = await held();
    await container.read(profileControllerProvider.notifier).submitForReview();

    expect(now(container)?.email, onFile);
  });

  test('a save that changes the email holds the new one', () async {
    final (_, container) = await held();
    final profile = container.read(profileControllerProvider.notifier);
    await profile.save({'email': 'new@example.com'});
    expect(now(container)?.email, 'new@example.com');

    await profile.save({'name': 'Tejas J'});
    expect(now(container)?.email, 'new@example.com');
  });

  test('a refused save changes nothing', () async {
    final (repo, container) = await held();
    repo.refuse = true;
    await container.read(profileControllerProvider.notifier).save({
      'email': 'new@example.com',
    });

    expect(now(container)?.email, onFile);
  });

  testWidgets('Edit Profile opened after a save shows the email', (
    tester,
  ) async {
    final (_, container) = await held();
    await container.read(profileControllerProvider.notifier).save({
      'name': 'Tejas J',
    });

    await pumpRouted(
      tester,
      UncontrolledProviderScope(
        container: container,
        child: const EditProfileScreen(),
      ),
      const [],
    );

    expect(find.text('Tejas J'), findsOneWidget);
    expect(find.widgetWithText(TextField, onFile), findsOneWidget);
  });
}
