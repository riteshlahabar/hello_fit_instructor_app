import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/auth/data/auth_providers.dart';
import 'package:trainer_app/features/auth/domain/app_session.dart';
import 'package:trainer_app/features/auth/domain/auth_attempt.dart';
import 'package:trainer_app/features/auth/domain/auth_repository.dart';
import 'package:trainer_app/features/auth/presentation/login_screen.dart';
import 'package:trainer_app/features/auth/presentation/register_screen.dart';

/// Records what intent each screen sends, and answers however the test asks.
class _FakeAuthRepository implements AuthRepository {
  _FakeAuthRepository({this.failure});

  final ApiFailure<OtpChallenge>? failure;
  AuthIntent? sentIntent;

  @override
  Future<ApiResult<OtpChallenge>> sendOtp(
    String mobile, {
    AuthIntent? intent,
    bool resend = false,
  }) async {
    sentIntent = intent;
    return failure ?? const ApiSuccess(OtpChallenge(sent: true));
  }

  @override
  Future<ApiResult<AppSession>> verifyOtp({
    required String mobile,
    required String code,
    AuthIntent? intent,
    RegistrationInput? registration,
  }) async => const ApiFailure(code: 'OTP_INVALID', message: 'nope');

  @override
  Future<void> logout() async {}

  @override
  Future<bool> hasStoredSession() async => false;
}

/// Both screens ask `context.canPop()` for their back arrow and push the OTP
/// route, so they need a real router — not a bare `home:`.
Future<void> _pump(
  WidgetTester tester,
  Widget screen,
  AuthRepository repo,
) async {
  final router = GoRouter(
    routes: [
      GoRoute(path: '/', builder: (context, state) => screen),
      GoRoute(
        path: '/login/otp',
        builder: (context, state) => const Scaffold(body: Text('otp')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [authRepositoryProvider.overrideWithValue(repo)],
      child: MaterialApp.router(theme: AppTheme.light(), routerConfig: router),
    ),
  );
  await tester.pump();
}

/// The CTA sits below the default 800x600 test viewport on both screens, so a
/// bare tap hit-tests empty space and silently does nothing — no error, just a
/// null intent. Scroll it in first.
Future<void> _tapCta(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(HFPrimaryButton));
  await tester.pumpAndSettle();
  await tester.tap(find.byType(HFPrimaryButton));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('login offers Register and sends intent LOGIN', (tester) async {
    final repo = _FakeAuthRepository();
    await _pump(tester, const LoginScreen(), repo);

    expect(find.text('Not registered yet? '), findsNothing);
    expect(find.textContaining('Not registered yet?'), findsOneWidget);
    expect(find.textContaining('SEND OTP'), findsOneWidget);
    // The password half of the pack's page 06 is deliberately absent.
    expect(find.textContaining('Password'), findsNothing);

    await tester.enterText(find.byType(TextField), '9876543210');
    await _tapCta(tester);

    expect(repo.sentIntent, AuthIntent.login);
  });

  testWidgets('login shows the signpost on its own field', (tester) async {
    final repo = _FakeAuthRepository(
      failure: const ApiFailure(
        code: 'ACCOUNT_NOT_REGISTERED',
        message: 'Not registered yet. Please register to continue.',
      ),
    );
    await _pump(tester, const LoginScreen(), repo);

    await tester.enterText(find.byType(TextField), '9876543210');
    await _tapCta(tester);

    expect(
      find.text('Not registered yet. Please register to continue.'),
      findsOneWidget,
    );
  });

  testWidgets('register validates every field before sending', (tester) async {
    final repo = _FakeAuthRepository();
    await _pump(tester, const RegisterScreen(), repo);

    expect(find.textContaining('Already registered?'), findsOneWidget);

    await _tapCta(tester);

    // One message per empty field, plus the consent line — and no request,
    // because nothing valid was typed.
    expect(find.text('Enter your first name'), findsOneWidget);
    expect(find.text('Enter your last name'), findsOneWidget);
    expect(find.text('Enter your email address'), findsOneWidget);
    expect(find.text('Enter your mobile number'), findsOneWidget);
    expect(
      find.text('Please accept the Terms & Conditions to continue'),
      findsOneWidget,
    );
    expect(repo.sentIntent, isNull);
  });

  testWidgets('register sends intent REGISTER once filled', (tester) async {
    final repo = _FakeAuthRepository();
    await _pump(tester, const RegisterScreen(), repo);

    final fields = find.byType(TextField);
    await tester.enterText(fields.at(0), 'Asha');
    await tester.enterText(fields.at(1), 'Rane');
    await tester.enterText(fields.at(2), 'asha@hellofit.test');
    await tester.enterText(fields.at(3), '9876543210');
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();

    await _tapCta(tester);

    expect(repo.sentIntent, AuthIntent.register);
  });
}
