import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/bookings/domain/booking_request.dart';
import 'package:trainer_app/features/bookings/presentation/booking_detail_screen.dart';

import 'support/fake_tab_repositories.dart';
import 'support/load_faults_harness.dart';
import 'support/refresh_harness.dart';

class _FlakyDetail extends FakeBookingsRepository {
  bool down = true;
  int calls = 0;

  @override
  Future<ApiResult<BookingDetail>> detail(String sessionId) async {
    calls++;
    if (down) return lost();
    return ApiSuccess(
      BookingDetail.fromJson({'sessionId': sessionId, 'status': 'ASSIGNED'}),
    );
  }
}

/// Page 32 says why it could not load at once, and a pull reads it again.
void main() {
  testWidgets('a failed read shows its error at once, and a pull recovers', (
    tester,
  ) async {
    final repo = _FlakyDetail();
    await pumpRouted(
      tester,
      const BookingDetailScreen(sessionId: 's1'),
      tabOverridesWith(bookings: repo),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 50));

    expect(find.text(offline), findsOneWidget);
    expect(find.byType(CircularProgressIndicator), findsNothing);

    repo.down = false;
    await pullDown(tester);
    expect(find.text(offline), findsNothing);
    expect(find.text('Session information'), findsOneWidget);
  });

  testWidgets('back online, it recovers without a pull', (tester) async {
    final repo = _FlakyDetail();
    await pumpRouted(
      tester,
      const BookingDetailScreen(sessionId: 's1'),
      tabOverridesWith(bookings: repo),
      settle: false,
    );
    await tester.pump(const Duration(milliseconds: 50));
    expect(find.text(offline), findsOneWidget);

    repo.down = false;
    await tester.pump(const Duration(seconds: 7));
    await tester.pumpAndSettle();
    expect(find.text('Session information'), findsOneWidget);
  });
}
