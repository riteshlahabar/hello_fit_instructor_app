import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/auth/data/auth_providers.dart';
import 'device_identity.dart';
import 'fcm_tokens.dart';
import 'push_repository.dart';
import 'push_service.dart';

final deviceIdentityProvider = Provider<DeviceIdentity>(
  (ref) => DeviceIdentity(ref.watch(tokenStoreProvider)),
);

final fcmTokensProvider = Provider<FcmTokens>((ref) => FcmTokens());

final pushRepositoryProvider = Provider<PushRepository>(
  (ref) => PushRepository(
    ref.watch(apiClientProvider),
    ref.watch(deviceIdentityProvider),
  ),
);

/// Lives for the life of the app — its listeners belong to the session, and
/// rebuilding it mid-session would deliver every message twice.
final pushServiceProvider = Provider<PushService>((ref) {
  final service = PushService(
    ref.watch(pushRepositoryProvider),
    ref.watch(fcmTokensProvider),
  );
  ref.onDispose(service.dispose);
  return service;
});

/// Ties push to the session: start on sign-in, stop on sign-out.
///
/// A provider rather than a `ref.listen` in a widget, so the rule lives in
/// one place and the router stays a router. Watch it once, high up; it has
/// no value of its own.
final pushBinderProvider = Provider<void>((ref) {
  final service = ref.watch(pushServiceProvider);

  if (ref.watch(authControllerProvider) is AuthSignedIn) {
    // Not awaited: the shell must draw now, and a token registering a moment
    // later is not something the trainer can perceive.
    service.start();
  } else {
    service.stop();
  }
});
