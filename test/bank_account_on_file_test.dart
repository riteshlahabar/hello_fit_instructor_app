import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/features/onboarding/presentation/bank_account_screen.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/bank_account.dart';

import 'support/fake_profile_repository.dart';

/// The trainer sees their own account number in full (client, 24-12-2026).
Future<void> _open(WidgetTester tester, Map<String, dynamic> json) async {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => const BankAccountScreen())],
  );
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        profileRepositoryProvider.overrideWithValue(
          FakeProfileRepository(bankAccount: BankAccount.fromJson(json)),
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  const bank = {
    'payoutMethod': 'BANK',
    'accountNumberMasked': '••••6789',
    'verified': false,
  };

  testWidgets('the number on file shows in full', (tester) async {
    await _open(tester, {...bank, 'accountNumber': '50100123456789'});

    expect(find.text('Account on file: 50100123456789'), findsOneWidget);
  });

  testWidgets('an older API that only masks still shows the mask', (
    tester,
  ) async {
    await _open(tester, bank);

    expect(find.text('Account on file: ••••6789'), findsOneWidget);
  });

  testWidgets('a number the server cannot read shows nothing', (tester) async {
    await _open(tester, {
      ...bank,
      'accountNumber': null,
      'accountNumberMasked': null,
    });

    expect(find.textContaining('Account on file'), findsNothing);
  });
}
