import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/app/session_scope.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/auth/data/auth_providers.dart';
import 'package:trainer_app/features/auth/domain/auth_repository.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';

import 'support/fake_profile_repository.dart';
import 'support/fake_tab_repositories.dart';

class _Auth implements AuthRepository {
  @override
  Future<bool> hasStoredSession() async => true;

  @override
  Future<void> logout() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

/// One trainer must never see what the last one loaded (client, 25-12-2026).
void main() {
  testWidgets('signing out drops the profile held in memory', (tester) async {
    await tester.pumpWidget(
      SessionScope(
        overrides: [
          authRepositoryProvider.overrideWithValue(_Auth()),
          ...tabOverrides,
        ],
        child: const MaterialApp(home: Text('app')),
      ),
    );
    ProviderContainer container() =>
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final before = container();

    await before.read(authControllerProvider.notifier).restore();
    await before.read(profileControllerProvider.future);
    expect(before.read(authControllerProvider), isA<AuthSignedIn>());

    await before.read(authControllerProvider.notifier).signOut();
    await tester.pumpAndSettle();

    expect(container(), isNot(same(before)));
    // Nothing carried over: the next read starts from nothing.
    expect(container().read(profileControllerProvider).value, isNull);
    expect(container().read(authControllerProvider), isA<AuthSignedOut>());
  });

  test('the login number is known after a restart, and after a save', () async {
    final fake = FakeProfileRepository(mobile: '9000000661');
    final container = ProviderContainer(
      overrides: [
        authRepositoryProvider.overrideWithValue(_Auth()),
        profileRepositoryProvider.overrideWithValue(fake),
      ],
    );
    addTearDown(container.dispose);
    container.listen(ownMobileProvider, (_, _) {});

    await container.read(authControllerProvider.notifier).restore();
    await container.read(profileControllerProvider.future);
    expect(container.read(ownMobileProvider), '9000000661');

    // The write routes answer without it.
    fake.mobile = null;
    await container.read(profileControllerProvider.notifier).save(const {});
    expect(container.read(ownMobileProvider), '9000000661');
  });

  test('a detail that is only a field name is not shown as the message', () {
    const code = ApiErrorCode.validationFailed;
    expect(
      envelopeMessage(code, 'Use another number', ['emergencyContactMobile']),
      'Use another number',
    );
    expect(
      envelopeMessage(code, 'Request validation failed', ['name is required']),
      'Name is required',
    );
  });
}
