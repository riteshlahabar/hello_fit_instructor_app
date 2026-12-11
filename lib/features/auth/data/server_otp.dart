import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';

/// The backend's own OTP, for test numbers only (client, 11-12-2026).
///
/// `POST /auth/mobile/check` answers `otpChannel: server` for a number listed
/// in the API's `OTP_TEST_NUMBERS` (never in production). Such a number skips
/// Firebase: the API's `otp/send` issues the fixed `123456` and `otp/verify`
/// returns the same session `firebase/verify` does.
class ServerOtp {
  ServerOtp(this._api);

  final ApiClient _api;

  /// The number the last check routed to the server, so the OTP screen and a
  /// resend take the same route. Null means Firebase.
  String? _serverMobile;

  bool isServer(String mobile) => _serverMobile == mobile;

  /// The two-door check. Remembers the channel it answers.
  Future<ApiResult<void>> check(Map<String, dynamic> body) async {
    final result = await _api.post<String>(
      '/auth/mobile/check',
      skipAuth: true,
      body: body,
      parse: (data) => '${(data as Map?)?['otpChannel'] ?? 'firebase'}',
    );

    return switch (result) {
      ApiSuccess(:final data) => () {
        _serverMobile = data == 'server' ? body['mobile'] as String : null;
        return const ApiSuccess<void>(null);
      }(),
      ApiFailure(
        :final code,
        :final message,
        :final details,
        :final statusCode,
      ) =>
        ApiFailure<void>(
          code: code,
          message: message,
          details: details,
          statusCode: statusCode,
        ),
    };
  }

  Future<ApiResult<void>> send(Map<String, dynamic> body) => _api.post<void>(
    '/auth/otp/send',
    skipAuth: true,
    body: body,
    parse: (_) {},
  );

  Future<ApiResult<Map<String, dynamic>>> verify(Map<String, dynamic> body) =>
      _api.post<Map<String, dynamic>>(
        '/auth/otp/verify',
        skipAuth: true,
        body: body,
        parse: (data) => data as Map<String, dynamic>,
      );

  void reset() => _serverMobile = null;
}
