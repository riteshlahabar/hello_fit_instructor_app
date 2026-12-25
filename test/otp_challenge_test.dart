import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/features/auth/domain/app_session.dart';

/// The expiry is a server timestamp, so it is read in either wire format.
void main() {
  DateTime? expiry(Object? value) =>
      OtpChallenge.fromJson({'sent': true, 'expiresAt': value}).expiresAt;

  test('reads dd-mm-yyyy HH:mm:ss as an IST clock', () {
    expect(expiry('25-12-2026 14:30:05'), DateTime.utc(2026, 12, 25, 9, 0, 5));
  });

  test('still reads ISO', () {
    expect(
      expiry('2026-12-25T09:00:05.000Z'),
      DateTime.utc(2026, 12, 25, 9, 0, 5),
    );
  });

  test('is null when absent or unreadable', () {
    expect(expiry(null), isNull);
    expect(expiry('soon'), isNull);
  });
}
