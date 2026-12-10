import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';

/// One time band of a range — page 67's `[09:00] to [12:00]` row.
///
/// The API sends the raw minutes **and** the 12-hour strings; the minutes are
/// what a time picker edits, the strings are what the screen prints, so both
/// are kept rather than re-derived.
@immutable
class SlotBand {
  const SlotBand({
    required this.startMinute,
    required this.endMinute,
    required this.startTime,
    required this.endTime,
  });

  factory SlotBand.fromJson(Map<String, dynamic> json) => SlotBand(
    startMinute: (json['startMinute'] as num?)?.toInt() ?? 0,
    endMinute: (json['endMinute'] as num?)?.toInt() ?? 0,
    startTime: json['startTime'] as String? ?? '',
    endTime: json['endTime'] as String? ?? '',
  );

  final int startMinute;
  final int endMinute;
  final String startTime;
  final String endTime;
}

/// One saved range: From date, To date, the weekdays inside it, its slots.
///
/// **Ranges add up** (client, 02-12-2026) — a trainer may hold several, and a
/// day covered twice is bookable in both windows. [rangeId] is what lets one
/// be deleted without touching the others.
@immutable
class AvailabilityRange {
  const AvailabilityRange({
    required this.rangeId,
    required this.fromDate,
    required this.toDate,
    required this.weekdays,
    required this.weekdayLabels,
    required this.slots,
  });

  factory AvailabilityRange.fromJson(Map<String, dynamic> json) =>
      AvailabilityRange(
        rangeId: json['rangeId'] as String? ?? '',
        fromDate: parseApiDate(json['fromDate']),
        toDate: parseApiDate(json['toDate']),
        weekdays: jsonIntList(json['weekdays']),
        weekdayLabels: jsonStringList(json['weekdayLabels']),
        slots: switch (json['slots']) {
          final List<dynamic> list =>
            list
                .map((e) => SlotBand.fromJson(e as Map<String, dynamic>))
                .toList(),
          _ => const <SlotBand>[],
        },
      );

  final String rangeId;
  final DateTime? fromDate;

  /// Null only on the legacy open-ended rows seeded before 02-12-2026.
  final DateTime? toDate;

  /// 0 = Sunday to 6 = Saturday.
  final List<int> weekdays;

  /// `Mon`, `Tue` … named by the API so the screen maps nothing itself.
  final List<String> weekdayLabels;
  final List<SlotBand> slots;

  /// `07-12-2026 → 13-12-2026`, or the From date alone where the API still
  /// holds an open-ended legacy row.
  String get span {
    final from = fromDate == null ? '' : formatDdMmYyyy(fromDate!);
    return toDate == null ? from : '$from → ${formatDdMmYyyy(toDate!)}';
  }
}

/// A date the trainer is blocked on, as `GET /app/instructor/availability`
/// returns it. Written by the admin panel, removable here.
@immutable
class BlockedDay {
  const BlockedDay({required this.id, required this.date, this.reason});

  factory BlockedDay.fromJson(Map<String, dynamic> json) => BlockedDay(
    id: json['id'] as String? ?? '',
    date: parseApiDate(json['date']),
    reason: json['reason'] as String?,
  );

  final String id;
  final DateTime? date;
  final String? reason;
}

List<int> jsonIntList(Object? value) => switch (value) {
  final List<dynamic> list =>
    list.map((e) => (e as num).toInt()).toList(growable: false),
  _ => const [],
};

List<String> jsonStringList(Object? value) => switch (value) {
  final List<dynamic> list => list.map((e) => e.toString()).toList(),
  _ => const [],
};
