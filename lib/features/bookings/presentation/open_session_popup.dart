import 'package:flutter/material.dart';

import '../domain/open_session.dart';
import 'widgets/open_session_dialog.dart';

/// Puts [OpenSessionDialog] on the root navigator and takes it away again.
/// `showDialog` gives no hold on the dialog it opens; this one must go by
/// itself when the session is ended or the trainer signs out.
class OpenSessionPopup {
  OpenSessionPopup(this._navigator);

  final GlobalKey<NavigatorState> _navigator;
  DialogRoute<bool>? _route;

  /// The sessions in the popup on screen, or in the last one.
  Set<String> sessionIds = const {};

  bool get isOpen => _route != null;

  /// True for "End session", false for "Later" and for a popup taken away.
  Future<bool> show(List<OpenSession> sessions) async {
    final navigator = _navigator.currentState;
    if (navigator == null) return false;

    sessionIds = {for (final session in sessions) session.sessionId};
    final route = _route = DialogRoute<bool>(
      context: navigator.context,
      builder: (_) => OpenSessionDialog(sessions: sessions),
    );

    final end = await navigator.push(route) ?? false;
    _route = null;
    return end;
  }

  void close() {
    final route = _route;
    if (route != null && route.isActive) route.navigator?.removeRoute(route);
  }
}
