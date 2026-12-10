import '../network/api_client.dart';
import '../network/api_result.dart';
import 'device_identity.dart';

/// The one call the push layer makes: `PUT /app/devices/token`.
///
/// Idempotent by design — the backend upserts on `(userId, deviceId)`, so
/// replaying the same token on every cold start costs one request and
/// changes nothing.
class PushRepository {
  const PushRepository(this._api, this._identity);

  final ApiClient _api;
  final DeviceIdentity _identity;

  Future<ApiResult<void>> registerToken(String fcmToken) async {
    return _api.put<void>(
      '/app/devices/token',
      body: {
        'platform': _identity.platform,
        'deviceId': await _identity.deviceId(),
        'fcmToken': fcmToken,
      },
      parse: (_) {},
    );
  }
}
