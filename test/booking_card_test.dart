import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/bookings/domain/booking_group.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/booking_card.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/booking_session_row.dart';

/// Page 30: one card per booking, sessions under the arrow (client,
/// 27-11-2026) — the same fold page 24's request cards got that morning.
void main() {
  BookingGroup group({required int sessions}) => BookingGroup.fromJson({
    'bookingId': 'bk-1',
    'bookingCode': 'HF-2711-0001',
    'client': {'id': 'c1', 'name': 'Aditi K.', 'initials': 'AK'},
    'service': 'Personal Training',
    'status': 'CONFIRMED',
    'bucket': 'confirmed',
    'statusLabel': 'CONFIRMED',
    'area': 'Kothrud, Pune',
    'persons': 1,
    'amount': 900.0 * sessions,
    'sessionCount': sessions,
    'sessionId': 'ses-1',
    'sessions': [
      for (var i = 1; i <= sessions; i++)
        {
          'sessionId': 'ses-$i',
          'status': 'CONFIRMED',
          'bucket': 'confirmed',
          'statusLabel': 'CONFIRMED',
          'service': 'Personal Training',
          'amount': 900.0,
          'slot': {
            'date': '0$i-12-2026',
            'time': '07:30 AM',
            'range': '07:30 AM – 08:30 AM',
            'durationMin': 60,
          },
        },
    ],
  });

  Future<List<String>> pumpCard(
    WidgetTester tester, {
    required int sessions,
  }) async {
    final opened = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: BookingCard(
            group: group(sessions: sessions),
            onOpenSession: opened.add,
          ),
        ),
      ),
    );

    return opened;
  }

  testWidgets('a package is one card, named by the client', (tester) async {
    await pumpCard(tester, sessions: 5);

    expect(find.byType(BookingCard), findsOneWidget);
    expect(find.text('Aditi K.'), findsOneWidget);
    expect(find.text('5 sessions'), findsOneWidget);
  });

  testWidgets('the sessions appear only on the arrow', (tester) async {
    await pumpCard(tester, sessions: 3);

    expect(find.byType(BookingSessionRow), findsNothing);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(BookingSessionRow), findsNWidgets(3));
    expect(find.text('02-12-2026'), findsOneWidget);
  });

  testWidgets('a session row opens its own session', (tester) async {
    final opened = await pumpCard(tester, sessions: 3);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();
    await tester.tap(find.text('03-12-2026'));
    await tester.pump();

    // The third session, not the first — page 32 is keyed by the session.
    expect(opened, ['ses-3']);
  });

  testWidgets('a single session keeps the straight-through arrow', (
    tester,
  ) async {
    final opened = await pumpCard(tester, sessions: 1);

    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.byIcon(Icons.keyboard_arrow_down_rounded), findsNothing);

    await tester.tap(find.text('Aditi K.'));
    await tester.pump();

    // No accordion of one: the head opens the session itself.
    expect(opened, ['ses-1']);
    expect(find.byType(BookingSessionRow), findsNothing);
  });
}
