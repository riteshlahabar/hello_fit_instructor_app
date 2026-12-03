import 'package:flutter/foundation.dart';

/// Which door the person came through — page 06 Login or page 09 Register
/// (client, 03-12-2026).
///
/// The API's `otp/send` and `otp/verify` both take it and refuse on a
/// mismatch: Login will not quietly create an account, Register will not
/// silently sign an existing trainer in. Sent on every call this app makes, so
/// the two screens can show "Not registered yet" and "Already registered"
/// instead of both landing in the same place.
enum AuthIntent {
  login('LOGIN'),
  register('REGISTER');

  const AuthIntent(this.wire);

  /// What goes on the wire. Never `name` — the API's values are upper-case and
  /// a rename here must not change the request.
  final String wire;
}

/// What page 09 asks for. Page 06 sends none of it.
///
/// No password: trainer sign-in is OTP only (client, 03-12-2026), so the
/// pack's Password / Confirm Password fields and pages 10–11 are not built.
@immutable
class RegistrationInput {
  const RegistrationInput({
    required this.firstName,
    required this.lastName,
    required this.email,
  });

  final String firstName;
  final String lastName;
  final String email;

  Map<String, dynamic> toJson() => {
    'firstName': firstName,
    'lastName': lastName,
    'email': email,
  };
}

/// One sign-in attempt, carried from page 06 or 09 to the OTP screen.
///
/// Page 08 is shared by both doors, so it cannot assume which one sent it: it
/// has to resend with the same intent and verify with the same registration,
/// or the API refuses a code it just issued. Passed as the route's `extra`
/// instead of the bare mobile string the single-door flow used.
@immutable
class AuthAttempt {
  const AuthAttempt({
    required this.mobile,
    required this.intent,
    this.registration,
  });

  final String mobile;
  final AuthIntent intent;

  /// Present only on a [AuthIntent.register] attempt.
  final RegistrationInput? registration;
}
