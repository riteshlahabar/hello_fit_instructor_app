import 'package:flutter/foundation.dart';

import 'open_session.dart';

/// The last time the popup was on screen, and for which sessions. Kept on the
/// phone, so that opening the app again does not bring it back too early.
@immutable
class ReminderMark {
  const ReminderMark({required this.at, required this.sessionIds});

  static ReminderMark? fromJson(Map<String, dynamic> json) {
    final at = DateTime.tryParse('${json['at']}');
    final ids = json['ids'];
    if (at == null || ids is! List) return null;
    return ReminderMark(at: at, sessionIds: {for (final id in ids) '$id'});
  }

  final DateTime at;
  final Set<String> sessionIds;

  Map<String, dynamic> toJson() => {
    'at': at.toUtc().toIso8601String(),
    'ids': sessionIds.toList(),
  };
}

/// What to do now: show [due], or look again at [nextAt]. Neither, when no
/// session is open.
@immutable
class ReminderPlan {
  const ReminderPlan({this.due = const [], this.nextAt});

  final List<OpenSession> due;
  final DateTime? nextAt;

  /// To remember that [due] was shown at [at].
  ReminderMark shownAt(DateTime at) => ReminderMark(
    at: at,
    sessionIds: {for (final session in due) session.sessionId},
  );
}

/// The popup's timing (client, 24-12-2026): when a started session's end
/// passes, then every [OpenSessions.remindEvery] until it is ended. All the
/// sessions past their end share one popup and one rhythm, oldest first.
ReminderPlan planReminder(
  OpenSessions open, {
  required DateTime now,
  ReminderMark? mark,
}) {
  final over = open.rows.where((s) => !s.endsAt.isAfter(now)).toList()
    ..sort((a, b) => a.endsAt.compareTo(b.endsAt));
  final nextEnd = open.rows
      .map((s) => s.endsAt)
      .where((end) => end.isAfter(now))
      .fold<DateTime?>(null, _earlier);

  if (over.isEmpty) return ReminderPlan(nextAt: nextEnd);

  final repeatAt = mark?.at.add(open.remindEvery);
  final due =
      mark == null ||
      over.any((s) => !mark.sessionIds.contains(s.sessionId)) ||
      !repeatAt!.isAfter(now) ||
      // The phone's clock was set back: the mark says nothing any more.
      mark.at.isAfter(now);

  return due
      ? ReminderPlan(due: over)
      : ReminderPlan(nextAt: _earlier(nextEnd, repeatAt));
}

DateTime _earlier(DateTime? a, DateTime b) =>
    a == null || b.isBefore(a) ? b : a;
