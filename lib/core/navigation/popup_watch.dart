import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Counts the popups on screen — dialogs, sheets and menus — so that one the
/// app opens by itself can wait for the one the trainer is reading.
class PopupWatch extends NavigatorObserver {
  final open = ValueNotifier<int>(0);

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route, 1);

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route, -1);

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) =>
      _add(route, -1);

  void _add(Route<dynamic> route, int by) {
    if (route is PopupRoute) open.value += by;
  }
}

/// On the router's root navigator, which is where every popup opens.
final popupWatchProvider = Provider<PopupWatch>((ref) => PopupWatch());
