import '../../../core/auth/firebase_phone_auth.dart';
import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/push/device_identity.dart';
import '../../../core/push/fcm_tokens.dart';
import '../../../core/storage/token_store.dart';
import '../domain/app_session.dart';
import '../domain/auth_attempt.dart';
import '../domain/auth_repository.dart';
import 'server_otp.dart';

/// Talks to `/auth/*`. The only place in the app that knows those paths.
///
/// **The OTP moved to Firebase on 03-12-2026** (client). The interface is
/// unchanged on purpose — pages 06, 07 and 09 and every error branch keep
/// working, and what changed is only who checks the code.
class ApiAuthRepository implements AuthRepository {
  ApiAuthRepository(
    this._api,
    this._tokens,
    this._identity,
    this._fcm,
    this._phoneAuth,
    this._serverOtp,
  );

  final ApiClient _api;
  final TokenStore _tokens;
  final DeviceIdentity _identity;
  final FcmTokens _fcm;
  final FirebasePhoneAuth _phoneAuth;
  final ServerOtp _serverOtp;

  /// Tells the API which profile a first login creates. Without it the account
  /// would be made a CUSTOMER and show in the admin panel's customer list
  /// instead of its trainer list (client, 27-11-2026). It is also what the
  /// intent check reads to know which profile counts as registered.
  static const _role = 'INSTRUCTOR';

  /// Asks the API whether this door will take the number, **then** asks
  /// Firebase to send the SMS.
  ///
  /// The check is a separate call now. It used to be free — `otp/send`
  /// refused before it spent an SMS — but Firebase sends the message itself,
  /// so without `mobile/check` the Login screen could not say "not
  /// registered yet" until after a code had been typed, which is exactly what
  /// the two-door rule exists to avoid.
  @override
  Future<ApiResult<OtpChallenge>> sendOtp(
    String mobile, {
    AuthIntent? intent,
    bool resend = false,
  }) async {
    final body = {'mobile': mobile, 'role': _role, 'intent': ?intent?.wire};

    if (!resend) {
      final allowed = await _serverOtp.check(body);
      if (allowed case final ApiFailure<void> f) return _fail(f);
    }

    // A test number (API `OTP_TEST_NUMBERS`) skips Firebase; code 123456.
    if (_serverOtp.isServer(mobile)) {
      final sent = await _serverOtp.send(body);
      if (sent case final ApiFailure<void> f) return _fail(f);
      return ApiSuccess(_challenge());
    }

    try {
      await _phoneAuth.start(mobile, resend: resend);
      // `expiresAt` is Firebase's own auto-retrieval window.
      return ApiSuccess(_challenge());
    } on PhoneAuthFailure catch (failure) {
      return ApiFailure<OtpChallenge>(
        code: failure.code,
        message: failure.message,
      );
    }
  }

  OtpChallenge _challenge() => OtpChallenge(
    sent: true,
    expiresAt: DateTime.now().add(const Duration(seconds: 60)),
  );

  @override
  Future<ApiResult<AppSession>> verifyOtp({
    required String mobile,
    required String code,
    AuthIntent? intent,
    RegistrationInput? registration,
  }) async {
    final common = {
      'role': _role,
      'intent': ?intent?.wire,
      'registration': ?registration?.toJson(),
      'device': await _device(),
    };
    final ApiResult<Map<String, dynamic>> result;

    if (_serverOtp.isServer(mobile)) {
      result = await _serverOtp.verify({
        'mobile': mobile,
        'code': code,
        ...common,
      });
    } else {
      final String idToken;
      try {
        idToken = await _phoneAuth.verify(code);
      } on PhoneAuthFailure catch (failure) {
        return ApiFailure<AppSession>(
          code: failure.code,
          message: failure.message,
        );
      }
      // `mobile` is deliberately not sent: the API reads it from the token.
      result = await _api.post<Map<String, dynamic>>(
        '/auth/firebase/verify',
        skipAuth: true,
        body: {'idToken': idToken, ...common},
        parse: (data) => data as Map<String, dynamic>,
      );
    }

    return switch (result) {
      ApiSuccess(:final data) => await _storeAndMap(data),
      final ApiFailure<Map<String, dynamic>> f => _fail(f),
    };
  }

  ApiFailure<T> _fail<T>(ApiFailure<Object?> f) => ApiFailure<T>(
    code: f.code,
    message: f.message,
    details: f.details,
    statusCode: f.statusCode,
  );

  Future<ApiResult<AppSession>> _storeAndMap(Map<String, dynamic> data) async {
    await _tokens.saveTokens(
      accessToken: data['accessToken'] as String,
      refreshToken: data['refreshToken'] as String,
    );
    return ApiSuccess(AppSession.fromJson(data));
  }

  @override
  Future<void> logout() async {
    final refreshToken = await _tokens.readRefreshToken();
    if (refreshToken != null) {
      await _api.post<dynamic>(
        '/auth/logout',
        body: {'refreshToken': refreshToken},
      );
    }
    await _tokens.clear();
    // Not this app's session, but a live Firebase credential could verify a
    // later login without a fresh code.
    await _phoneAuth.reset();
    _serverOtp.reset();
  }

  @override
  Future<bool> hasStoredSession() async =>
      await _tokens.readAccessToken() != null;

  /// The handset, for the login body. `deviceId` is what a logout revokes
  /// the refresh chain by; `fcmToken` is what makes that logout also stop
  /// push, because the backend nulls the token on the row it revokes.
  ///
  /// The token is omitted rather than sent null when FCM is unavailable —
  /// `PushService` registers it later if it ever arrives.
  Future<Map<String, dynamic>> _device() async {
    final fcmToken = await _fcm.current();

    return {
      'platform': _identity.platform,
      'deviceId': await _identity.deviceId(),
      'fcmToken': ?fcmToken,
    };
  }
}
