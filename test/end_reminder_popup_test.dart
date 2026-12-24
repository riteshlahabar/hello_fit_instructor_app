import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/navigation/app_location.dart';
import 'package:trainer_app/features/auth/data/auth_providers.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/open_session_dialog.dart';

import 'support/end_reminder_harness.dart';

/// The "session still open" popup in the running app (client, 24-12-2026).
void main() {
  const idA = '0f8b9f4e-0000-4000-8000-00000000000a';
  const idB = '0f8b9f4e-0000-4000-8000-00000000000b';
  final popup = find.byType(OpenSessionDialog);

  ReminderApp app(WidgetTester tester, {MemoryStore? store}) {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    return ReminderApp(tester, FakeOpenSessions(), store ?? MemoryStore());
  }

  testWidgets('comes when the end passes, and again 30 minutes after Later', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, 10);
    await a.open();
    expect(popup, findsNothing);
    await a.wait(8);
    expect(popup, findsNothing);
    await a.wait(2);
    expect(popup, findsOneWidget);
    expect(find.text('Session still open'), findsOneWidget);
    expect(find.text('Priya S.'), findsOneWidget);
    expect(find.textContaining('Yoga\n'), findsOneWidget);
    expect(find.text("End it with the client's End OTP."), findsOneWidget);

    await a.tap('Later');
    expect(popup, findsNothing);
    await a.wait(29);
    expect(popup, findsNothing);
    await a.wait(1);
    expect(popup, findsOneWidget);
  });

  testWidgets('reads the API at the due moments, not in between', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, -5);
    await a.open();
    await a.tap('Later');
    final reads = a.api.reads;
    for (var i = 0; i < 29; i += 1) {
      await a.wait(1);
    }
    expect(a.api.reads, reads);
  });

  testWidgets('a restart does not bring it back early', (tester) async {
    final store = MemoryStore();
    final first = app(tester, store: store)..addSession(idA, -5);
    await first.open();
    await first.tap('Later');
    await first.wait(10);

    final second = app(tester, store: store);
    second.api.open.addAll(first.api.open);
    await second.open();
    expect(popup, findsNothing);
    await second.wait(20);
    expect(popup, findsOneWidget);
  });

  testWidgets('nothing in the background, and one on the way back', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, 5);
    await a.open();
    await a.background(120);
    expect(popup, findsNothing);
    await a.foreground();
    expect(popup, findsOneWidget);
  });

  testWidgets('several sessions share one popup, oldest first', (tester) async {
    final a = app(tester)
      ..addSession(idB, -5)
      ..addSession(idA, -90);
    await a.open();
    expect(popup, findsOneWidget);
    expect(find.text('2 sessions still open'), findsOneWidget);
    await a.tap('End session');
    expect(a.router.location, '/bookings/$idA');
  });

  testWidgets('waits for the End OTP step, and is over once it is ended', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, -5);
    await a.open();
    await a.tap('End session');
    await a.tap('End session');
    expect(find.text('End OTP from the client'), findsOneWidget);
    await a.wait(40);
    expect(popup, findsNothing);
    await a.tap('Back');
    expect(popup, findsOneWidget);
    await a.tap('End session');
    expect(a.router.location, '/bookings/$idA');

    await a.tap('End session');
    await tester.enterText(find.byType(TextField).first, '7360');
    await tester.pumpAndSettle();
    await a.wait(90);
    expect(popup, findsNothing);
  });

  testWidgets('goes by itself when the session was ended elsewhere', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, -5);
    await a.open();
    expect(popup, findsOneWidget);
    a.api.open.clear();
    await a.background(1);
    await a.foreground();
    expect(popup, findsNothing);
  });

  testWidgets('signing out takes it away for good', (tester) async {
    final a = app(tester)..addSession(idA, -5);
    await a.open();
    await a.container.read(authControllerProvider.notifier).signOut();
    await tester.pumpAndSettle();
    expect(popup, findsNothing);
    await a.wait(60);
    expect(popup, findsNothing);
    expect(a.router.location, '/intro');
  });

  testWidgets('not on the splash, and not in the signup', (tester) async {
    final a = app(tester)..addSession(idA, -5);
    await a.start(landing: '/onboarding/profile');
    await tester.pump(const Duration(milliseconds: 600));
    expect(a.router.location, '/splash');
    expect(popup, findsNothing);
    await tester.pump(const Duration(milliseconds: 800));
    await tester.pumpAndSettle();
    expect(a.router.location, '/onboarding/profile');
    expect(popup, findsNothing);
  });

  testWidgets('waits for another popup', (tester) async {
    final a = app(tester)..addSession(idA, 5);
    await a.open();
    final context = tester.element(find.byType(Navigator).first);
    showDialog<void>(
      context: context,
      useRootNavigator: false,
      builder: (_) => const AlertDialog(title: Text('Another')),
    );
    await a.wait(10);
    expect(popup, findsNothing);
    a.router.routerDelegate.navigatorKey.currentState!.pop();
    await tester.pumpAndSettle();
    expect(popup, findsOneWidget);
  });

  testWidgets('quiet without a network, and tries again later', (tester) async {
    final a = app(tester)..addSession(idA, -5);
    a.api.offline = true;
    await a.open();
    expect(popup, findsNothing);
    expect(tester.takeException(), isNull);
    final reads = a.api.reads;
    await a.wait(4);
    expect(a.api.reads, reads);
    a.api.offline = false;
    await a.wait(1);
    expect(popup, findsOneWidget);
  });

  testWidgets('a tapped push opens page 32 and stands for the popup', (
    tester,
  ) async {
    final a = app(tester)..addSession(idA, -5);
    await a.start();
    // From a closed app the tap is there before the splash is over.
    a.pushTaps.add('/bookings/$idA');
    await tester.pump(const Duration(milliseconds: 1400));
    await tester.pumpAndSettle();
    expect(a.router.location, '/bookings/$idA');
    expect(popup, findsNothing);
    await a.wait(31);
    expect(popup, findsOneWidget);
  });

  testWidgets('other push links are left alone', (tester) async {
    final a = app(tester);
    await a.open();
    a.pushTaps.add('/instructor/schedule');
    await tester.pumpAndSettle();
    expect(a.router.location, '/');
  });
}
