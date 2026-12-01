import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/core/theme/tokens.dart';
import 'package:trainer_app/features/dashboard/domain/dashboard_summary.dart';
import 'package:trainer_app/features/dashboard/presentation/widgets/request_card.dart';
import 'package:trainer_app/features/dashboard/presentation/widgets/verification_banner.dart';

/// Page 24's request card and status strip (client, 27-11-2026): one card per
/// booking with the sessions under the arrow, and a green strip once the
/// trainer is approved.
void main() {
  const request = BookingRequestPreview(
    initials: 'AK',
    title: 'Aditi K.',
    subtitle: 'From Aditi K. · Personal Training',
    sessionId: 'ses-1',
    sessions: [
      RequestSessionPreview(
        requestId: 'req-1',
        sessionId: 'ses-1',
        service: 'Personal Training',
        date: '02-12-2026',
        range: '07:30 AM – 08:30 AM',
      ),
      RequestSessionPreview(
        requestId: 'req-2',
        sessionId: 'ses-2',
        service: 'Personal Training',
        date: '04-12-2026',
        range: '07:30 AM – 08:30 AM',
      ),
    ],
  );

  Future<List<String>> pumpCard(
    WidgetTester tester, {
    BookingRequestPreview row = request,
  }) async {
    final reviewed = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: RequestCard(request: row, onReview: reviewed.add),
        ),
      ),
    );

    return reviewed;
  }

  testWidgets('the card is headed by the client, not "New client request"', (
    tester,
  ) async {
    await pumpCard(tester);

    expect(find.text('Aditi K.'), findsOneWidget);
    expect(find.text('New client request'), findsNothing);
    // The line under it is the pack's, unchanged.
    expect(find.text('From Aditi K. · Personal Training'), findsOneWidget);
    expect(find.text('2 sessions in this request'), findsOneWidget);
  });

  testWidgets('the sessions and their Review buttons open on the arrow', (
    tester,
  ) async {
    final reviewed = await pumpCard(tester);

    // Closed: the card reviews nothing on its own.
    expect(find.text('Review'), findsNothing);
    expect(find.text('02-12-2026'), findsNothing);

    await tester.tap(find.byIcon(Icons.keyboard_arrow_down_rounded));
    await tester.pumpAndSettle();

    expect(find.text('02-12-2026'), findsOneWidget);
    expect(find.text('04-12-2026'), findsOneWidget);
    expect(find.text('Review'), findsNWidgets(2));

    // The second row reviews the second session, not the card's first.
    await tester.tap(find.text('Review').last);
    await tester.pumpAndSettle();
    expect(reviewed, ['ses-2']);
  });

  testWidgets('a one-session request keeps the straight-through arrow', (
    tester,
  ) async {
    final reviewed = await pumpCard(
      tester,
      row: BookingRequestPreview(
        initials: 'RM',
        title: 'Rahul M.',
        subtitle: 'From Rahul M. · Yoga',
        sessionId: 'ses-9',
        sessions: const [
          RequestSessionPreview(
            requestId: 'req-9',
            sessionId: 'ses-9',
            service: 'Yoga',
            date: '06-12-2026',
            range: '06:00 AM – 07:00 AM',
          ),
        ],
      ),
    );

    expect(find.byIcon(Icons.chevron_right_rounded), findsOneWidget);
    expect(find.text('1 sessions in this request'), findsNothing);

    await tester.tap(find.byIcon(Icons.chevron_right_rounded));
    await tester.pumpAndSettle();
    expect(reviewed, ['ses-9']);
  });

  testWidgets('approved paints the status strip green', (tester) async {
    Future<Color?> bandOf(VerificationState state) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(body: VerificationBanner(state: state)),
        ),
      );

      // The band is the outer Container; the inner one is the tag chip.
      final box = tester.widget<Container>(
        find
            .descendant(
              of: find.byType(VerificationBanner),
              matching: find.byType(Container),
            )
            .first,
      );

      return (box.decoration as BoxDecoration?)?.color;
    }

    expect(await bandOf(VerificationState.approved), HFColors.okBg);
    expect(await bandOf(VerificationState.pending), HFColors.statusBg);
    expect(await bandOf(VerificationState.rejected), HFColors.statusBg);
  });
}
