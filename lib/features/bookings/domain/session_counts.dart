import 'package:flutter/foundation.dart';

import 'booking_models.dart';

/// How many of a booking's sessions are left, done and lost (client,
/// 24-12-2026). The API counts them over the whole booking, whichever tab is
/// open, and decides [fullyCompleted]; nothing is worked out here.
@immutable
class SessionCounts {
  const SessionCounts({
    required this.pending,
    required this.completed,
    required this.cancelled,
    required this.total,
    required this.fullyCompleted,
  });

  /// Null from an API that does not send the counts yet.
  static SessionCounts? maybeFromJson(Object? json) => switch (json) {
    final Map<String, dynamic> map => SessionCounts(
      pending: (map['pending'] as num?)?.toInt() ?? 0,
      completed: (map['completed'] as num?)?.toInt() ?? 0,
      cancelled: (map['cancelled'] as num?)?.toInt() ?? 0,
      total: (map['total'] as num?)?.toInt() ?? 0,
      fullyCompleted: map['fullyCompleted'] as bool? ?? false,
    ),
    _ => null,
  };

  final int pending;
  final int completed;
  final int cancelled;
  final int total;
  final bool fullyCompleted;
}

/// The pill and the date of the **whole** booking: its next session, else the
/// last one delivered. The card's own fields speak for the open tab's rows.
@immutable
class BookingOverall {
  const BookingOverall({
    required this.bucket,
    required this.statusLabel,
    required this.slot,
  });

  static BookingOverall? maybeFromJson(Object? json) => switch (json) {
    final Map<String, dynamic> map => BookingOverall(
      bucket: map['bucket'] as String? ?? 'pending',
      statusLabel: map['statusLabel'] as String? ?? '',
      slot: SessionSlot.fromJson(
        (map['slot'] as Map<String, dynamic>?) ?? const {},
      ),
    ),
    _ => null,
  };

  final String bucket;
  final String statusLabel;
  final SessionSlot slot;
}
