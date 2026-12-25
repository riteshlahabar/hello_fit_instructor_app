import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_client.dart';
import '../../../core/network/api_result.dart';
import '../../../core/auth/firebase_phone_auth.dart';
import '../../../core/push/device_identity.dart';
import '../../../core/push/fcm_tokens.dart';
import '../../../core/storage/token_store.dart';
import '../domain/app_session.dart';
import '../domain/auth_attempt.dart';
import '../domain/auth_repository.dart';
import 'server_otp.dart';
import 'api_auth_repository.dart';

final tokenStoreProvider = Provider<TokenStore>((ref) => TokenStore());

final apiClientProvider = Provider<ApiClient>((ref) {
  final client = ApiClient(ref.watch(tokenStoreProvider));
  client.onSessionExpired = () {
    if (ref.mounted) ref.read(authControllerProvider.notifier).onSessionLost();
  };
  return client;
});

/// Built here rather than read from `push_providers.dart`: that file imports
/// this one for the auth state, and the pair must not import each other.
/// Holds the Firebase verificationId between the number screen and the OTP
/// screen, so it must outlive both.
final firebasePhoneAuthProvider = Provider<FirebasePhoneAuth>(
  (ref) => FirebasePhoneAuth(),
);

final authRepositoryProvider = Provider<AuthRepository>(
  (ref) => ApiAuthRepository(
    ref.watch(apiClientProvider),
    ref.watch(tokenStoreProvider),
    DeviceIdentity(ref.watch(tokenStoreProvider)),
    FcmTokens(),
    ref.watch(firebasePhoneAuthProvider),
    ServerOtp(ref.watch(apiClientProvider)),
  ),
);

/// Where the app is, as far as sign-in goes.
sealed class AuthState {
  const AuthState();
}

/// Splash is still reading the token store.
class AuthUnknown extends AuthState {
  const AuthUnknown();
}

class AuthSignedOut extends AuthState {
  const AuthSignedOut();
}

class AuthSignedIn extends AuthState {
  const AuthSignedIn(this.session, {this.landingRoute});

  /// Null when the app started with a stored token and has not re-read the
  /// person yet — the token is enough to enter the shell.
  final AppSession? session;

  /// The first screen this sign-in should show, resolved **before** the state
  /// flipped so the router can redirect straight there. Null when the session
  /// was restored from the keystore: the splash resolves that one itself.
  final String? landingRoute;
}

/// How the session before this one ended, or null on a fresh launch. Set by
/// `SessionScope`; the new session then opens signed out, with no splash.
final endedSessionProvider = Provider<AuthSignedOut?>((ref) => null);

/// Owns the session. Screens read it; nothing else writes tokens.
class AuthController extends Notifier<AuthState> {
  @override
  AuthState build() => ref.read(endedSessionProvider) ?? const AuthUnknown();

  AuthRepository get _repo => ref.read(authRepositoryProvider);

  /// Splash calls this once.
  ///
  /// A failure to read the keystore must not leave the app on [AuthUnknown] —
  /// that state keeps the router pinned to the splash screen forever.
  Future<void> restore() async {
    try {
      state = await _repo.hasStoredSession()
          ? const AuthSignedIn(null)
          : const AuthSignedOut();
    } catch (_) {
      state = const AuthSignedOut();
    }
  }

  Future<ApiResult<OtpChallenge>> sendOtp(
    String mobile, {
    AuthIntent? intent,
  }) => _repo.sendOtp(mobile, intent: intent);

  /// Checks the code and stores the tokens. Deliberately does **not** sign in:
  /// flipping the state redirects the router off the OTP screen, so the caller
  /// resolves where this person lands first and then calls [completeSignIn].
  /// Signing in here made every new number race the redirect to the shell and
  /// usually lose its registration wizard.
  ///
  /// The tokens are live the moment this returns, so the caller's profile call
  /// is authenticated even though the app is not yet "signed in".
  Future<ApiResult<AppSession>> verifyOtp({
    required String mobile,
    required String code,
    AuthIntent? intent,
    RegistrationInput? registration,
  }) => _repo.verifyOtp(
    mobile: mobile,
    code: code,
    intent: intent,
    registration: registration,
  );

  /// Signs in, naming the screen the router must land on.
  void completeSignIn(AppSession session, {required String landingRoute}) =>
      state = AuthSignedIn(session, landingRoute: landingRoute);

  Future<void> signOut() async {
    await _repo.logout();
    state = const AuthSignedOut();
  }

  /// Called by the API client when a refresh fails.
  void onSessionLost() {
    if (ref.mounted) state = const AuthSignedOut();
  }
}

final authControllerProvider = NotifierProvider<AuthController, AuthState>(
  AuthController.new,
);
