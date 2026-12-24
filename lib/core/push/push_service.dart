import 'dart:async';

import 'package:firebase_messaging/firebase_messaging.dart';

import 'fcm_tokens.dart';
import 'push_repository.dart';

/// Firebase Cloud Messaging for the trainer app: ask for permission, hand the
/// token to the backend, keep handing it over when FCM rotates it, and turn a
/// tapped notification into a route the router can follow.
///
/// Nothing here draws anything. A foreground message is published on
/// [messages] and a tapped one on [deepLinks].
class PushService {
  PushService(this._repository, this._tokens);

  final PushRepository _repository;
  final FcmTokens _tokens;

  final _messages = StreamController<RemoteMessage>.broadcast();
  final _deepLinks = StreamController<String>.broadcast();

  StreamSubscription<String>? _tokenRefresh;
  StreamSubscription<RemoteMessage>? _foreground;
  StreamSubscription<RemoteMessage>? _opened;

  /// Messages that arrived while the app was in front. Android shows no
  /// system notification for these — surfacing them is the shell's job.
  Stream<RemoteMessage> get messages => _messages.stream;

  /// The `deepLink` the backend's `FcmPushSender` puts in `data`, emitted when
  /// a notification is tapped.
  Stream<String> get deepLinks => _deepLinks.stream;

  /// Call once the trainer is signed in — the register route needs a bearer,
  /// and a signed-out app has no user to attach a token to.
  ///
  /// Safe to call again on a later sign-in: every listener is replaced, never
  /// stacked, so a second login does not deliver each message twice.
  Future<void> start() async {
    await _listenForTaps();
    await _tokens.requestPermission();

    final token = await _tokens.current();
    if (token != null) await _repository.registerToken(token);

    await _tokenRefresh?.cancel();
    _tokenRefresh = _tokens.onRefresh.listen(_repository.registerToken);

    await _foreground?.cancel();
    _foreground = FirebaseMessaging.onMessage.listen(_messages.add);
  }

  /// First of all, so that a tap does not wait for the token to be sent.
  Future<void> _listenForTaps() async {
    await _opened?.cancel();
    _opened = FirebaseMessaging.onMessageOpenedApp.listen(_onOpened);

    // A notification that launched the app from cold never reaches
    // onMessageOpenedApp — it waits here instead, delivered exactly once.
    final initial = await FirebaseMessaging.instance.getInitialMessage();
    if (initial != null) _onOpened(initial);
  }

  /// Drops the listeners at sign-out. The token itself is cleared server-side
  /// by `POST /auth/logout`, so there is nothing to unregister from here.
  Future<void> stop() async {
    await _tokenRefresh?.cancel();
    await _foreground?.cancel();
    await _opened?.cancel();
    _tokenRefresh = null;
    _foreground = null;
    _opened = null;
  }

  void _onOpened(RemoteMessage message) {
    final link = message.data['deepLink'];
    if (link is String && link.isNotEmpty) _deepLinks.add(link);
  }

  void dispose() {
    unawaited(stop());
    unawaited(_messages.close());
    unawaited(_deepLinks.close());
  }
}
