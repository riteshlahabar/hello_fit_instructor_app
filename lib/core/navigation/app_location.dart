import 'package:go_router/go_router.dart';

/// Where the app is, for code that sits above the router and so has no route
/// of its own to ask.
extension AppLocation on GoRouter {
  /// The page on top, pushed ones included. Empty before the first one.
  String get location {
    final matches = routerDelegate.currentConfiguration;
    return matches.isEmpty ? '' : matches.last.matchedLocation;
  }

  /// Past the splash, login, OTP and signup screens.
  bool get isPastSignup {
    final at = location;
    return at.isNotEmpty &&
        !const {'/splash', '/intro', '/register'}.contains(at) &&
        !at.startsWith('/login') &&
        !at.startsWith('/onboarding');
  }
}
