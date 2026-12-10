import 'dart:io';

import '../storage/token_store.dart';

/// The handset's identity, as the backend's `devices` table wants it.
///
/// Reads and writes the **same** `hf_device_id` the login call has always
/// used. Two ids would mean two device rows for one phone: the login row
/// holding the deviceId the access token carries, and a push row holding the
/// FCM token — and `POST /auth/logout`, which revokes by the token's
/// deviceId, would clear the wrong one and leave push running.
class DeviceIdentity {
  const DeviceIdentity(this._tokens);

  final TokenStore _tokens;

  static const _deviceIdKey = 'hf_device_id';

  /// ANDROID or IOS — must match the backend's `DevicePlatform` enum.
  String get platform => Platform.isIOS ? 'IOS' : 'ANDROID';

  /// A stable per-install id, minted on first call.
  Future<String> deviceId() async {
    final existing = await _tokens.readValue(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) return existing;

    final fresh = 'trainer-${DateTime.now().microsecondsSinceEpoch}';
    await _tokens.writeValue(_deviceIdKey, fresh);
    return fresh;
  }
}
