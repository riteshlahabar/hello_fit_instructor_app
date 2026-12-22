import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import 'availability_models.dart';

/// What a save may contain, as the API states it.
///
/// Read off the wire rather than held here, because the window, the step and
/// the caps are `app_settings` policy: a copy in Flutter would be a policy
/// value living outside `settings.defaults.ts`.
@immutable
class RangeLimits {
  const RangeLimits({
    this.openMinute = 0,
    this.closeMinute = 1440,
    this.openTime = '',
    this.closeTime = '',
    this.stepMinutes = 30,
    this.maxSlots = 12,
    this.maxRangeDays = 730,
    this.minSessionGapMin = 0,
    this.maxSessionGapMin = 120,
  });

  factory RangeLimits.fromJson(Map<String, dynamic> json) => RangeLimits(
    openMinute: (json['openMinute'] as num?)?.toInt() ?? 0,
    closeMinute: (json['closeMinute'] as num?)?.toInt() ?? 1440,
    openTime: json['openTime'] as String? ?? '',
    closeTime: json['closeTime'] as String? ?? '',
    stepMinutes: (json['stepMinutes'] as num?)?.toInt() ?? 30,
    maxSlots: (json['maxSlots'] as num?)?.toInt() ?? 12,
    maxRangeDays: (json['maxRangeDays'] as num?)?.toInt() ?? 730,
    minSessionGapMin: (json['minSessionGapMin'] as num?)?.toInt() ?? 0,
    maxSessionGapMin: (json['maxSessionGapMin'] as num?)?.toInt() ?? 120,
  );

  final int openMinute;
  final int closeMinute;
  final String openTime;
  final String closeTime;
  final int stepMinutes;
  final int maxSlots;
  final int maxRangeDays;

  /// The least and the most the break between sessions may be, in minutes.
  final int minSessionGapMin;
  final int maxSessionGapMin;
}

/// One month of page 67: the ranges touching it, the days they cover, the
/// blocked dates, and whether this trainer may write at all.
@immutable
class AvailabilityMonth {
  const AvailabilityMonth({
    required this.month,
    required this.ranges,
    required this.coveredDays,
    required this.blockedDays,
    required this.canEdit,
    required this.today,
    required this.limits,
    this.sessionGapMin,
    this.notice,
  });

  factory AvailabilityMonth.fromJson(Map<String, dynamic> json) =>
      AvailabilityMonth(
        month: json['month'] as String? ?? '',
        ranges: switch (json['ranges']) {
          final List<dynamic> list =>
            list
                .map(
                  (e) => AvailabilityRange.fromJson(e as Map<String, dynamic>),
                )
                .toList(),
          _ => const <AvailabilityRange>[],
        },
        coveredDays: jsonStringList(json['coveredDays']).toSet(),
        blockedDays: switch (json['blockedDays']) {
          final List<dynamic> list =>
            list
                .map((e) => BlockedDay.fromJson(e as Map<String, dynamic>))
                .toList(),
          _ => const <BlockedDay>[],
        },
        canEdit: json['canEdit'] as bool? ?? false,
        today: parseApiDate(json['today']),
        limits: switch (json['limits']) {
          final Map<String, dynamic> map => RangeLimits.fromJson(map),
          _ => const RangeLimits(),
        },
        sessionGapMin: (json['sessionGapMin'] as num?)?.toInt(),
      );

  /// `mm-yyyy`, echoed by the API.
  final String month;
  final List<AvailabilityRange> ranges;

  /// `dd-mm-yyyy` days a range covers — the calendar's green dots. A set, so
  /// the calendar asks once per cell.
  final Set<String> coveredDays;
  final List<BlockedDay> blockedDays;

  /// False while the application is pending: the screen draws read-only.
  final bool canEdit;

  /// Today in Asia/Kolkata, per the API. Null only if the field is missing,
  /// which an older build of the API would do.
  final DateTime? today;
  final RangeLimits limits;

  /// Break between sessions in force, in minutes: this trainer's own, or the
  /// API's default until they set one. Null only if the field is missing,
  /// which an older build of the API would do — the field is then left out.
  final int? sessionGapMin;

  /// The envelope's own `message` — *"No availability set yet …"*. Kept on the
  /// model so the empty state shows the API's words, not a second copy.
  final String? notice;

  bool get isEmpty => ranges.isEmpty;

  AvailabilityMonth withNotice(String? message) => AvailabilityMonth(
    month: month,
    ranges: ranges,
    coveredDays: coveredDays,
    blockedDays: blockedDays,
    canEdit: canEdit,
    today: today,
    limits: limits,
    sessionGapMin: sessionGapMin,
    notice: message,
  );
}
