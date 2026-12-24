import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/network/api_result.dart';
import 'package:trainer_app/features/bookings/data/bookings_providers.dart';
import 'package:trainer_app/features/bookings/domain/booking_request.dart';
import 'package:trainer_app/features/bookings/presentation/booking_detail_screen.dart';

import 'support/fake_tab_repositories.dart';

/// Start session and End session on page 32 (client, 24-12-2026): the Start
/// OTP opens the session, and only then is End session offered, with an OTP of
/// its own.
class _Session extends FakeBookingsRepository {
  _Session({this.status = 'ASSIGNED', this.today = true});

  static const startOtp = '4821';
  static const endOtp = '7360';

  String status;
  final bool today;
  final calls = <String>[];
  ApiFailure<void>? refuseWith;

  bool get _open => status == 'ASSIGNED';

  @override
  Future<ApiResult<BookingDetail>> detail(String sessionId) async => ApiSuccess(
    BookingDetail.fromJson({
      'sessionId': sessionId,
      'status': status,
      'statusLabel': status.replaceAll('_', ' '),
      'canStart': _open && today,
      'canComplete': status == 'IN_PROGRESS',
      'canCancel': _open,
    }),
  );

  Future<ApiResult<void>> _answer(
    String name,
    String otp,
    String right,
    String next,
  ) async {
    calls.add('$name $otp');
    if (refuseWith case final refusal?) return refusal;
    if (otp != right) {
      return ApiFailure(
        code: 'OTP_INVALID',
        message: 'Incorrect ${name == 'start' ? 'Start' : 'End'} OTP',
      );
    }
    status = next;
    return const ApiSuccess(null);
  }

  @override
  Future<ApiResult<void>> start(String sessionId, {required String otp}) =>
      _answer('start', otp, startOtp, 'IN_PROGRESS');

  @override
  Future<ApiResult<void>> complete(String sessionId, {required String otp}) =>
      _answer('end', otp, endOtp, 'COMPLETED');
}

void main() {
  Future<void> open(WidgetTester tester, _Session session) async {
    tester.view.physicalSize = const Size(390, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...tabOverrides,
          bookingsRepositoryProvider.overrideWithValue(session),
        ],
        child: const MaterialApp(home: BookingDetailScreen(sessionId: 's1')),
      ),
    );
    await tester.pumpAndSettle();
  }

  /// Filling the last box submits, as it does on the login screen.
  Future<void> type(WidgetTester tester, String otp) async {
    await tester.enterText(find.byType(TextField).first, otp);
    await tester.pumpAndSettle();
  }

  testWidgets('start, then end, each with its own OTP', (tester) async {
    final session = _Session();
    await open(tester, session);

    expect(find.text('Start session'), findsOneWidget);
    expect(find.text('End session'), findsNothing);

    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    expect(find.text('Start OTP from the client'), findsOneWidget);
    await type(tester, _Session.startOtp);

    expect(find.text('End session'), findsOneWidget);
    expect(find.text('Start session'), findsNothing);
    expect(find.text('IN PROGRESS'), findsOneWidget);

    await tester.tap(find.text('End session'));
    await tester.pumpAndSettle();
    expect(find.text('End OTP from the client'), findsOneWidget);
    // The Start OTP is not carried over into these boxes.
    expect(find.text('4'), findsNothing);
    await type(tester, _Session.endOtp);

    expect(session.calls, ['start 4821', 'end 7360']);
    expect(find.text('End session'), findsNothing);
    expect(find.text('Cancel'), findsNothing);
  });

  testWidgets('a wrong Start OTP says so and starts nothing', (tester) async {
    final session = _Session();
    await open(tester, session);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    await type(tester, '1111');

    expect(find.text('Incorrect Start OTP'), findsOneWidget);
    expect(find.text('Start OTP from the client'), findsOneWidget);
    expect(session.status, 'ASSIGNED');
  });

  testWidgets('the Start OTP does not end a session', (tester) async {
    final session = _Session(status: 'IN_PROGRESS');
    await open(tester, session);
    await tester.tap(find.text('End session'));
    await tester.pumpAndSettle();
    await type(tester, _Session.startOtp);

    expect(find.text('Incorrect End OTP'), findsOneWidget);
    expect(session.status, 'IN_PROGRESS');
  });

  testWidgets('an unfinished OTP is not sent', (tester) async {
    final session = _Session();
    await open(tester, session);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    await type(tester, '12');
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();

    expect(find.text('Enter the four-digit Start OTP.'), findsOneWidget);
    expect(session.calls, isEmpty);
  });

  testWidgets('before its day the button is there but does nothing', (
    tester,
  ) async {
    final session = _Session(today: false);
    await open(tester, session);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();

    expect(find.text('Start OTP from the client'), findsNothing);
    expect(find.text('Cancel'), findsOneWidget);
  });

  testWidgets('too many tries reads as a wait, not as an error code', (
    tester,
  ) async {
    final session = _Session()
      ..refuseWith = const ApiFailure(
        code: 'RATE_LIMITED',
        message: 'ThrottlerException: Too Many Requests',
      );
    await open(tester, session);
    await tester.tap(find.text('Start session'));
    await tester.pumpAndSettle();
    await type(tester, '1111');

    expect(
      find.text('Too many tries. Please wait 15 minutes.'),
      findsOneWidget,
    );
  });
}
