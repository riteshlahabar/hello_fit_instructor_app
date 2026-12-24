import 'dart:async';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/core/widgets/hf_primary_button.dart';
import 'package:trainer_app/features/onboarding/data/trainer_rules_providers.dart';
import 'package:trainer_app/features/onboarding/domain/trainer_rules.dart';
import 'package:trainer_app/features/onboarding/presentation/submit_screen.dart';
import 'package:trainer_app/features/onboarding/presentation/widgets/signature_box.dart';
import 'package:trainer_app/features/profile/data/profile_providers.dart';
import 'package:trainer_app/features/profile/domain/instructor_profile.dart';

import 'fake_profile_repository.dart';

const signMessage = 'Please sign in the box';
const submitLabel = 'SUBMIT FOR VERIFICATION   →';
const signedAt = '24-12-2026 14:03:11';

/// A network that never answers. `pressSubmit` runs on the real clock, and
/// there the web fonts would try to download and fail the test.
class _NoNetwork extends HttpOverrides {
  @override
  HttpClient createHttpClient(SecurityContext? context) => _SilentClient();
}

class _SilentClient extends Fake implements HttpClient {
  @override
  Future<HttpClientRequest> openUrl(String method, Uri url) =>
      Completer<HttpClientRequest>().future;
}

/// Answers like the server: signing once makes the next read say signed.
class FakeTrainerRules implements TrainerRulesRepository {
  FakeTrainerRules({this.signed = false, this.loadFails = false});

  bool signed;
  bool loadFails;
  String version = 'v1';

  /// Set to refuse the next signature.
  ApiFailure<void>? refusal;
  final sent = <({String version, Uint8List png})>[];

  @override
  Future<ApiResult<TrainerRules>> load() async => loadFails
      ? const ApiFailure(code: 'NETWORK_ERROR', message: 'No connection')
      : ApiSuccess(
          TrainerRules(
            version: version,
            title: 'Rules & Regulations',
            notice: 'Sample text: to be replaced',
            rules: [for (var i = 1; i <= 7; i++) 'Rule number $i. ' * 5],
            signedAt: signed ? signedAt : null,
          ),
        );

  @override
  Future<ApiResult<void>> sign({
    required String version,
    required Uint8List png,
  }) async {
    if (refusal case final refusal?) return refusal;
    sent.add((version: version, png: png));
    signed = true;
    return const ApiSuccess(null);
  }
}

class CountingSubmits extends FakeProfileRepository {
  CountingSubmits() : super(stage: 'APPLIED');

  int submits = 0;

  @override
  Future<ApiResult<InstructorProfile>> submitForReview() {
    submits++;
    return super.submitForReview();
  }
}

/// Page 21 at [size], ready to use.
Future<CountingSubmits> pumpSubmit(
  WidgetTester tester,
  FakeTrainerRules rules, {
  Size size = const Size(360, 740),
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  HttpOverrides.global = _NoNetwork();

  final profile = CountingSubmits();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        trainerRulesRepositoryProvider.overrideWithValue(rules),
        profileRepositoryProvider.overrideWithValue(profile),
      ],
      child: MaterialApp.router(
        theme: AppTheme.light(),
        routerConfig: GoRouter(
          routes: [
            GoRoute(path: '/', builder: (_, _) => const SubmitScreen()),
            GoRoute(
              path: '/onboarding/status',
              builder: (_, _) => const Scaffold(body: Text('STATUS PAGE')),
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return profile;
}

double pageOffset(WidgetTester tester) => tester
    .state<ScrollableState>(find.byType(Scrollable).first)
    .position
    .pixels;

/// Draws a zig-zag in the box, the way a finger does.
Future<void> signInBox(WidgetTester tester) async {
  await tester.ensureVisible(find.byType(SignatureBox));
  await tester.pumpAndSettle();
  final box = tester.getRect(find.byType(SignatureBox));
  final finger = await tester.startGesture(box.topLeft + const Offset(30, 40));
  for (var i = 0; i < 6; i++) {
    await finger.moveBy(Offset(25, i.isEven ? 80 : -80));
    await tester.pump();
  }
  await finger.up();
  await tester.pumpAndSettle();
}

/// Ticks the terms when asked to, presses Submit and lets the PNG be made —
/// real async work, which the fake test clock would never finish.
Future<void> pressSubmit(WidgetTester tester, {bool tick = true}) async {
  if (tick) {
    await tester.ensureVisible(find.byType(Checkbox));
    await tester.pumpAndSettle();
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
  }
  await tester.ensureVisible(find.text(submitLabel));
  await tester.pumpAndSettle();
  await tester.runAsync(() => tester.tap(find.text(submitLabel)));

  // Until the button stops being busy, not for a fixed time: how long the PNG
  // takes depends on how loaded the machine is.
  final busy = find.byWidgetPredicate((w) => w is HFPrimaryButton && w.busy);
  for (var i = 0; i < 200; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 50)),
    );
    await tester.pump();
    if (busy.evaluate().isEmpty) break;
  }
  await tester.pumpAndSettle();
}
