import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/dates/app_date.dart';
import 'package:trainer_app/features/bookings/domain/end_reminder.dart';
import 'package:trainer_app/features/bookings/domain/open_session.dart';

import 'support/end_reminder_harness.dart';

/// When the "session still open" popup is due (client, 24-12-2026).
void main() {
  DateTime at(String clock) => parseApiDateTime('24-12-2026 $clock:00')!;

  OpenSessions open(Map<String, String> ends, {int every = 30}) => OpenSessions(
    remindEvery: Duration(minutes: every),
    rows: [
      for (final MapEntry(key: id, value: end) in ends.entries)
        openSession(id, at(end)),
    ],
  );

  List<String> ids(ReminderPlan plan) => [
    for (final session in plan.due) session.sessionId,
  ];

  ReminderMark mark(String clock, Set<String> shown) =>
      ReminderMark(at: at(clock), sessionIds: shown);

  test('the end comes off the wire as an IST clock', () {
    expect(at('08:30'), DateTime.utc(2026, 12, 24, 3));
    expect(parseApiDateTime('24-12-2026'), isNull);
    expect(parseApiDateTime('31-02-2026 08:30:00'), isNull);
    expect(parseApiDateTime(null), isNull);
  });

  test('nothing open, nothing to do', () {
    final plan = planReminder(OpenSessions.empty, now: at('10:00'));
    expect(plan.due, isEmpty);
    expect(plan.nextAt, isNull);
  });

  test('not before the end, and then at the end', () {
    final sessions = open({'a': '10:00'});
    final early = planReminder(sessions, now: at('09:59'));
    expect(early.due, isEmpty);
    expect(early.nextAt, at('10:00'));
    expect(ids(planReminder(sessions, now: at('10:00'))), ['a']);
  });

  test('again after 30 minutes, not sooner', () {
    final sessions = open({'a': '10:00'});
    final shown = mark('10:05', {'a'});
    final waiting = planReminder(sessions, now: at('10:34'), mark: shown);
    expect(waiting.due, isEmpty);
    expect(waiting.nextAt, at('10:35'));
    expect(ids(planReminder(sessions, now: at('10:35'), mark: shown)), ['a']);
  });

  test('the interval is the one the API sends', () {
    final plan = planReminder(
      open({'a': '10:00'}, every: 2),
      now: at('10:02'),
      mark: mark('10:00', {'a'}),
    );
    expect(ids(plan), ['a']);
  });

  test('several sessions: one popup, oldest first, one rhythm', () {
    final sessions = open({'late': '11:10', 'old': '10:00', 'next': '12:00'});
    final shown = mark('11:00', {'old'});

    final wait = planReminder(sessions, now: at('11:05'), mark: shown);
    expect(wait.nextAt, at('11:10'), reason: 'the next end comes first');

    final both = planReminder(sessions, now: at('11:10'), mark: shown);
    expect(ids(both), ['old', 'late']);

    final after = both.shownAt(at('11:10'));
    final then = planReminder(sessions, now: at('11:30'), mark: after);
    expect(then.due, isEmpty);
    expect(then.nextAt, at('11:40'));
  });

  test('a clock set back does not silence it', () {
    final plan = planReminder(
      open({'a': '10:00'}),
      now: at('10:10'),
      mark: mark('13:00', {'a'}),
    );
    expect(ids(plan), ['a']);
  });

  test('the mark survives being saved', () {
    final saved = ReminderMark.fromJson(mark('10:05', {'a', 'b'}).toJson());
    expect(saved?.at, at('10:05'));
    expect(saved?.sessionIds, {'a', 'b'});
    expect(ReminderMark.fromJson(const {'at': 'x'}), isNull);
  });
}
