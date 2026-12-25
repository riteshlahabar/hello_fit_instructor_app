import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
// Riverpod 3 exports `Override` from `misc.dart`, not the main library.
import 'package:flutter_riverpod/misc.dart' show Override;

import '../features/auth/data/auth_providers.dart';

/// Holds everything the app keeps in memory for **one** signed-in person.
///
/// Signing out replaces the whole provider scope, so nothing the last person
/// loaded can be drawn for the next one (client, 25-12-2026: found first in the
/// customer app).
/// A list of providers to clear would miss the next one somebody adds.
class SessionScope extends StatefulWidget {
  const SessionScope({super.key, required this.child, this.overrides = const []});

  final Widget child;

  /// For tests: applied to every session, not only the first.
  final List<Override> overrides;

  @override
  State<SessionScope> createState() => _SessionScopeState();
}

class _SessionScopeState extends State<SessionScope> {
  var _session = 0;
  AuthSignedOut? _ended;

  @override
  Widget build(BuildContext context) {
    return ProviderScope(
      key: ValueKey(_session),
      overrides: [
        ...widget.overrides,
        endedSessionProvider.overrideWithValue(_ended),
      ],
      child: _SignOutWatch(
        onSignedOut: (ended) => setState(() {
          _session++;
          _ended = ended;
        }),
        child: widget.child,
      ),
    );
  }
}

class _SignOutWatch extends ConsumerWidget {
  const _SignOutWatch({required this.onSignedOut, required this.child});

  final ValueChanged<AuthSignedOut> onSignedOut;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(authControllerProvider, (was, now) {
      if (now is AuthSignedOut && was is AuthSignedIn) onSignedOut(now);
    });
    return child;
  }
}
