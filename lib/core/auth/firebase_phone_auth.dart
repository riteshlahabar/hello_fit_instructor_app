import 'dart:async';

import 'package:firebase_auth/firebase_auth.dart';

/// The Firebase half of sign-in (client, 03-12-2026): Firebase sends the SMS
/// and checks the code, and hands back an ID token this backend trusts.
///
/// Deliberately **stateful across two screens**. Page 06 (Login) or page 09
/// (Register) starts the verification and page 07 completes it, so the
/// `verificationId` Firebase returns in between has to live somewhere;
/// holding it here keeps it out of the widgets and out of the route
/// arguments.
///
/// Nothing here talks to the API. Exchanging the ID token for a session is
/// `AuthRepository`'s job — this class only proves the number.
class FirebasePhoneAuth {
  FirebasePhoneAuth({FirebaseAuth? auth})
    : _auth = auth ?? FirebaseAuth.instance;

  final FirebaseAuth _auth;

  String? _verificationId;
  int? _resendToken;

  /// Set when Android's SMS auto-retrieval completed the sign-in on its own,
  /// before the person typed anything. [verify] then ignores the code it is
  /// given, because the credential is already in hand.
  PhoneAuthCredential? _autoCredential;

  /// Starts the verification. Completes when Firebase has sent the SMS, or
  /// throws [PhoneAuthFailure] when it refuses.
  ///
  /// `+91` is added here: the app collects ten digits and the backend stores
  /// ten digits, so E.164 exists only on the wire to Firebase.
  Future<void> start(String mobile, {bool resend = false}) async {
    final completer = Completer<void>();
    _autoCredential = null;

    await _auth.verifyPhoneNumber(
      phoneNumber: '+91$mobile',
      forceResendingToken: resend ? _resendToken : null,
      // Firebase's own ceiling. The screens hold Resend shut for 45s anyway.
      timeout: const Duration(seconds: 60),
      verificationCompleted: (credential) {
        // Android only, and not guaranteed — the handset read the SMS itself.
        _autoCredential = credential;
      },
      verificationFailed: (error) {
        if (!completer.isCompleted) {
          completer.completeError(PhoneAuthFailure.from(error));
        }
      },
      codeSent: (verificationId, resendToken) {
        _verificationId = verificationId;
        _resendToken = resendToken;
        if (!completer.isCompleted) completer.complete();
      },
      codeAutoRetrievalTimeout: (verificationId) {
        _verificationId = verificationId;
        if (!completer.isCompleted) completer.complete();
      },
    );

    return completer.future;
  }

  /// Checks the code and returns a Firebase ID token for the backend.
  ///
  /// Throws [PhoneAuthFailure] on a wrong or expired code, so the repository
  /// can map it onto the same `OTP_INVALID` / `OTP_EXPIRED` the screens
  /// already handle.
  Future<String> verify(String smsCode) async {
    final credential =
        _autoCredential ??
        PhoneAuthProvider.credential(
          verificationId: _verificationId ?? '',
          smsCode: smsCode,
        );

    try {
      final result = await _auth.signInWithCredential(credential);
      final token = await result.user?.getIdToken();

      if (token == null) {
        throw const PhoneAuthFailure(
          code: 'OTP_INVALID',
          message: 'Could not complete sign-in. Please try again.',
        );
      }

      return token;
    } on FirebaseAuthException catch (error) {
      throw PhoneAuthFailure.from(error);
    }
  }

  /// Called at sign-out. The Firebase session is not this app's session —
  /// leaving it signed in would let a stale credential verify a later login.
  Future<void> reset() async {
    _verificationId = null;
    _resendToken = null;
    _autoCredential = null;
    await _auth.signOut();
  }
}

/// A Firebase failure already translated into the backend's error codes, so
/// every screen's existing `switch` keeps working unchanged.
class PhoneAuthFailure implements Exception {
  const PhoneAuthFailure({required this.code, required this.message});

  factory PhoneAuthFailure.from(FirebaseAuthException error) {
    return switch (error.code) {
      'invalid-verification-code' ||
      'invalid-verification-id' => const PhoneAuthFailure(
        code: 'OTP_INVALID',
        message: 'That code is not correct.',
      ),
      'session-expired' || 'code-expired' => const PhoneAuthFailure(
        code: 'OTP_EXPIRED',
        message: 'That code expired. Request a new one.',
      ),
      'too-many-requests' => const PhoneAuthFailure(
        code: 'RATE_LIMITED',
        message: 'Too many attempts. Please try again in a few minutes.',
      ),
      'invalid-phone-number' => const PhoneAuthFailure(
        code: 'VALIDATION_FAILED',
        message: 'That mobile number is not valid.',
      ),
      'quota-exceeded' => const PhoneAuthFailure(
        code: 'RATE_LIMITED',
        message: 'SMS is temporarily unavailable. Please try again later.',
      ),
      'network-request-failed' => const PhoneAuthFailure(
        code: 'NETWORK_ERROR',
        message: 'No connection. Check your network and try again.',
      ),
      _ => PhoneAuthFailure(
        code: 'INTERNAL_ERROR',
        message: error.message ?? 'Sign-in failed. Please try again.',
      ),
    };
  }

  final String code;
  final String message;

  @override
  String toString() => 'PhoneAuthFailure($code): $message';
}
