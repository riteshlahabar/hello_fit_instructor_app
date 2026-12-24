import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/navigation/app_location.dart';
import '../../../core/navigation/popup_watch.dart';
import '../../auth/data/auth_providers.dart';
import '../data/bookings_providers.dart';
import '../data/end_reminder_providers.dart';
import '../domain/end_reminder.dart';
import 'open_session_popup.dart';

/// Shows the popup about sessions left open past their end, and opens page 32
/// from it or from a tapped push (client, 24-12-2026).
///
/// Wraps the whole app. It keeps one timer, set to the next moment something
/// is due, and looks again when the app comes back to the front, the sessions
/// are read again, or whatever was in the popup's way has gone.
class EndReminderHost extends ConsumerStatefulWidget {
  const EndReminderHost({super.key, required this.router, required this.child});

  final GoRouter router;
  final Widget child;

  @override
  ConsumerState<EndReminderHost> createState() => _EndReminderHostState();
}

class _EndReminderHostState extends ConsumerState<EndReminderHost>
    with WidgetsBindingObserver {
  /// Without a network, how long until the next try.
  static const _offlineRetry = Duration(minutes: 5);

  /// Read again before a popup if older: one may be ended on another phone.
  static const _fresh = Duration(minutes: 1);

  static final _bookingLink = RegExp(r'^/bookings/([0-9a-fA-F-]{36})$');

  late final _popups = ref.read(popupWatchProvider).open;
  late final _endStep = ref.read(endStepOpenProvider);
  late final _now = ref.read(nowProvider);
  late final _marks = ref.read(reminderMarksProvider);

  /// What the popup waits for: a page change, another popup, the End OTP step.
  late final _signals = Listenable.merge([
    widget.router.routerDelegate,
    _popups,
    _endStep,
  ]);
  StreamSubscription<String>? _links;
  Timer? _timer;
  bool _queued = false;

  /// When the sessions were last read.
  DateTime? _readAt;

  late final _popup = OpenSessionPopup(
    widget.router.routerDelegate.navigatorKey,
  );

  /// A tapped push still to be opened, and that it stands for the popup.
  String? _tapped;
  bool _cameFromPush = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _signals.addListener(_lookSoon);
    ref.listenManual(openSessionsProvider, (_, next) {
      if (!next.isLoading) _readAt = _now();
      _lookSoon();
    });
    ref.listenManual(authControllerProvider, (_, next) {
      if (next is AuthSignedOut) _tapped = null;
      if (next is! AuthSignedIn) _popup.close();
    });
    _links = ref.read(pushLinksProvider).listen(_onPushTapped);
    unawaited(_marks.load().then((_) => _lookSoon()));
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _signals.removeListener(_lookSoon);
    unawaited(_links?.cancel());
    _timer?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _reread();
  }

  void _reread() {
    ref.invalidate(openSessionsProvider);
    _lookSoon();
  }

  /// Several signals in one frame are one look, taken once the frame is done.
  /// Not sooner: on a page change the old page is still on the navigator until
  /// then, and a popup opened over it would be removed with it.
  void _lookSoon() {
    if (_queued) return;
    _queued = true;
    WidgetsBinding.instance
      ..addPostFrameCallback((_) {
        _queued = false;
        if (mounted) _look();
      })
      ..ensureVisualUpdate();
  }

  void _look() {
    _timer?.cancel();
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    final inFront = lifecycle == null || lifecycle == AppLifecycleState.resumed;
    if (!inFront || !_marks.isLoaded || !_signedIn) return;
    if (!widget.router.isPastSignup) return;

    if (_tapped case final sessionId?) {
      _tapped = null;
      _popup.close();
      return _openBooking(sessionId);
    }

    final sessions = ref.read(openSessionsProvider);
    if (sessions.isLoading) return;
    if (sessions.error case final error?) {
      if (error is OpenSessionsFailed && error.offline) {
        _timer = Timer(_offlineRetry, _reread);
      }
      return;
    }

    final open = sessions.requireValue;
    if (_popup.isOpen) {
      final left = open.rows.any(
        (s) => _popup.sessionIds.contains(s.sessionId),
      );
      if (!left) _popup.close();
      return;
    }

    final plan = planReminder(open, now: _now(), mark: _marks.last);
    if (plan.due.isEmpty) {
      _cameFromPush = false;
      if (plan.nextAt case final at?) {
        _timer = Timer(at.difference(_now()), _look);
      }
      return;
    }

    // Whatever is in the way signals when it goes.
    if (_popups.value > 0 || _endStep.value) return;

    final readAt = _readAt;
    if (readAt == null || _now().difference(readAt).abs() > _fresh) {
      return ref.invalidate(openSessionsProvider);
    }

    if (_cameFromPush) {
      _cameFromPush = false;
      _marks.save(plan.shownAt(_now()));
      return _lookSoon();
    }

    unawaited(_show(plan));
  }

  Future<void> _show(ReminderPlan plan) async {
    _marks.save(plan.shownAt(_now()));
    final end = await _popup.show(plan.due);
    if (!mounted) return;

    // The wait counts from when it was put away, not from when it came up.
    if (_signedIn) _marks.save(plan.shownAt(_now()));
    if (end) _openBooking(plan.due.first.sessionId);
    _lookSoon();
  }

  void _onPushTapped(String link) {
    final sessionId = _bookingLink.firstMatch(link)?.group(1);
    if (sessionId == null) return;
    _tapped = sessionId;
    _cameFromPush = true;
    _lookSoon();
  }

  void _openBooking(String sessionId) {
    final page = '/bookings/$sessionId';
    ref.invalidate(bookingDetailProvider(sessionId));
    if (widget.router.location != page) unawaited(widget.router.push(page));
  }

  bool get _signedIn => ref.read(authControllerProvider) is AuthSignedIn;

  @override
  Widget build(BuildContext context) => widget.child;
}
