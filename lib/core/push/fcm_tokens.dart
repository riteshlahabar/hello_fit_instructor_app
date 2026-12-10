import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

/// The FCM token, and nothing else.
///
/// It is its own class because two callers need the token and only one of
/// them wants the rest of the push machinery: `ApiAuthRepository` sends it
/// with the login body, and `PushService` keeps it current afterwards.
/// Injecting this instead of `FirebaseMessaging` also keeps the auth
/// repository testable without a Firebase binding.
class FcmTokens {
  FcmTokens({FirebaseMessaging? messaging})
    : _messaging = messaging ?? FirebaseMessaging.instance;

  final FirebaseMessaging _messaging;

  /// Null on a handset where FCM cannot run — no Play Services, no network,
  /// an emulator without Google APIs. Never throws: push being unavailable
  /// must not stop a trainer signing in.
  Future<String?> current() async {
    try {
      return await _messaging.getToken();
    } catch (error) {
      debugPrint('FcmTokens: no token on this device — $error');
      return null;
    }
  }

  /// Fires whenever FCM replaces the token, which it does on its own schedule
  /// as well as on reinstall and clear-data.
  Stream<String> get onRefresh => _messaging.onTokenRefresh;

  /// Android 13+ needs POST_NOTIFICATIONS at runtime; older Android returns
  /// authorized without a prompt, and iOS shows the system sheet.
  Future<void> requestPermission() => _messaging.requestPermission();
}
