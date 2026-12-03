import '../../../core/network/api_result.dart';
import 'app_session.dart';
import 'auth_attempt.dart';

/// Sign-in, stated without naming HTTP. Spec §4.1 is OTP only — the app has no
/// password login, that is the admin panel's (`/admin/auth/login`).
abstract interface class AuthRepository {
  /// `POST /auth/otp/send`
  ///
  /// [intent] names the door (page 06 or page 09) so the API can refuse before
  /// it spends an SMS — an unknown number on Login, a known one on Register.
  Future<ApiResult<OtpChallenge>> sendOtp(String mobile, {AuthIntent? intent});

  /// `POST /auth/otp/verify` — also stores the token pair.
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
