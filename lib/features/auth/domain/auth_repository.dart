import '../../../core/network/api_result.dart';
import 'app_session.dart';
import 'auth_attempt.dart';

/// Sign-in, stated without naming HTTP. Spec §4.1 is OTP only — the app has no
/// password login, that is the admin panel's (`/admin/auth/login`).
abstract interface class AuthRepository {
  /// `POST /auth/mobile/check`, then Firebase sends the SMS (client,
  /// 03-12-2026).
  ///
  /// [intent] names the door (page 06 or page 09) so the API can refuse before
  /// an SMS is spent — an unknown number on Login, a known one on Register.
  /// [resend] skips the check: the door was already settled on the first try.
  Future<ApiResult<OtpChallenge>> sendOtp(
    String mobile, {
    AuthIntent? intent,
    bool resend = false,
  });

  /// `POST /auth/firebase/verify` — also stores the token pair.
  ///
  /// [registration] carries page 09's name and email, and is required by the
  /// API whenever [intent] is [AuthIntent.register].
  Future<ApiResult<AppSession>> verifyOtp({
    required String mobile,
    required String code,
    AuthIntent? intent,
    RegistrationInput? registration,
  });

  /// `POST /auth/logout`, then clears the stored tokens either way.
  Future<void> logout();

  /// True when a token pair is already on the device.
  Future<bool> hasStoredSession();
}
