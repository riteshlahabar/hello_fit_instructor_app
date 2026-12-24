import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/bookings/domain/booking_group.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/booking_card.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/booking_session_row.dart';
import 'package:trainer_app/features/bookings/presentation/widgets/session_count_labels.dart';

/// Page 30's card says how many sessions are left (client, 24-12-2026).
void main() {
  Map<String, dynamic> slot(String date) => {
    'date': date,
    'time': '07:00 AM',
    'range': '07:00 AM – 08:00 AM',
    'durationMin': 60,
  };

  /// [rows] is what the open tab matched; the counts are the whole booking's.
  BookingGroup group({
    int rows = 6,
    int pending = 0,
    int completed = 0,
    int cancelled = 0,
    String pill = 'CONFIRMED',
    bool withCounts = true,
  }) => BookingGroup.fromJson({
    'bookingId': 'bk-1',
    'bookingCode': 'HF-1',
    'client': {'id': 'c1', 'name': 'Aditi K.', 'initials': 'AK'},
    'service': 'Personal Training',
    'status': 'CANCELLED_BY_CUSTOMER',
    'bucket': 'cancelled',
    'statusLabel': 'CANCELLED',
    'area': 'Kothrud, Pune',
    'amount': 900.0 * rows,
    'sessionCount': rows,
    'sessionId': 'ses-1',
    if (withCounts) ...{
      'sessionCounts': {
        'pending': pending,
        'completed': completed,
        'cancelled': cancelled,
        'total': pending + completed + cancelled,
        'fullyCompleted': pending == 0 && completed > 0,
      },
      'overall': {
        'bucket': pill.toLowerCase(),
        'statusLabel': pill,
        'slot': slot('26-12-2026'),
      },
    },
    'sessions': [
      for (var i = 1; i <= rows; i++)
        {'sessionId': 'ses-$i', 'slot': slot('0$i-12-2026'), 'amount': 900.0},
    ],
  });

  Future<List<String>> pump(
    WidgetTester tester,
    BookingGroup group, {
    double width = 360,
    double scale = 1,
  }) async {
    final opened = <String>[];
    tester.view.physicalSize = Size(width, 700);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(scale)),
          child: Scaffold(
            body: BookingCard(group: group, onOpenSession: opened.add),
          ),
        ),
      ),
    );
    return opened;
  }

  double bar(WidgetTester tester) => tester
      .widget<LinearProgressIndicator>(find.byType(LinearProgressIndicator))
      .value!;

  testWidgets('six sessions, two done', (tester) async {
    await pump(tester, group(pending: 4, completed: 2));

    expect(find.text('Pending 4'), findsOneWidget);
    expect(find.text('Completed 2'), findsOneWidget);
    expect(find.text('Total 6'), findsOneWidget);
    expect(find.textContaining('Cancelled'), findsNothing);
    expect(find.text('CONFIRMED'), findsOneWidget);
    expect(find.text('Next session'), findsOneWidget);
    expect(find.text('26-12-2026, 07:00 AM'), findsOneWidget);
    expect(bar(tester), closeTo(2 / 6, .001));
  });

  testWidgets('completed only when none is left', (tester) async {
    await pump(tester, group(completed: 6, pill: 'COMPLETED'));

    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('Total 6'), findsOneWidget);
    expect(find.textContaining('Pending'), findsNothing);
    expect(find.text('Last session'), findsOneWidget);
    expect(bar(tester), 1);
  });

  testWidgets('a cancelled session is counted beside the rest', (tester) async {
    await pump(tester, group(completed: 5, cancelled: 1, pill: 'COMPLETED'));

    expect(find.text('COMPLETED'), findsOneWidget);
    expect(find.text('Cancelled 1'), findsOneWidget);
    expect(find.text('Total 6'), findsOneWidget);
  });

  testWidgets('all cancelled keeps the cancelled pill, with the counts', (
    tester,
  ) async {
    await pump(tester, group(rows: 2, cancelled: 2, pill: 'CANCELLED'));

    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('Cancelled 2'), findsOneWidget);
    expect(find.text('Total 2'), findsOneWidget);
  });

  testWidgets('one cancelled row on its tab does not speak for the booking', (
    tester,
  ) async {
    final opened = await pump(
      tester,
      group(rows: 1, pending: 4, completed: 1, cancelled: 1),
    );

    expect(find.text('CONFIRMED'), findsOneWidget);
    expect(find.text('CANCELLED'), findsNothing);
    expect(find.text('Total 6'), findsOneWidget);

    // The head opens the rows, not a session it does not name.
    await tester.tap(find.text('Aditi K.'));
    await tester.pumpAndSettle();
    expect(opened, isEmpty);
    expect(find.byType(BookingSessionRow), findsOneWidget);
  });

  testWidgets('one session keeps its plain card', (tester) async {
    await pump(tester, group(rows: 1, cancelled: 1, pill: 'CANCELLED'));

    expect(find.byType(SessionCountLabels), findsNothing);
    expect(find.text('CANCELLED'), findsOneWidget);
    expect(find.text('01-12-2026'), findsOneWidget);
  });

  testWidgets('a server without the counts draws the old card', (tester) async {
    await pump(tester, group(withCounts: false));

    expect(find.byType(SessionCountLabels), findsNothing);
    expect(find.text('6 sessions'), findsOneWidget);
    expect(find.text('CANCELLED'), findsOneWidget);
  });

  testWidgets('nothing overflows on a small phone with large text', (
    tester,
  ) async {
    await pump(
      tester,
      group(pending: 24, completed: 12, cancelled: 10, pill: 'IN PROGRESS'),
      width: 320,
      scale: 1.3,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Total 46'), findsOneWidget);
  });
}
