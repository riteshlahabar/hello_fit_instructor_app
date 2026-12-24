import 'package:flutter/foundation.dart';

import 'booking_models.dart';
import 'session_counts.dart';

/// One session inside a page-30 card (client, 27-11-2026).
///
/// It keeps its own `sessionId`, because page 32 is keyed by the session and
/// never by the booking, and its own status, because a package's sessions are
/// completed and cancelled one at a time.
@immutable
class BookingGroupSession {
  const BookingGroupSession({
    required this.sessionId,
    required this.status,
    required this.bucket,
    required this.statusLabel,
    required this.service,
    required this.slot,
    required this.amount,
  });

  factory BookingGroupSession.fromJson(Map<String, dynamic> json) =>
      BookingGroupSession(
        sessionId: json['sessionId'] as String? ?? '',
        status: json['status'] as String? ?? '',
        bucket: json['bucket'] as String? ?? 'pending',
        statusLabel: json['statusLabel'] as String? ?? '',
        service: json['service'] as String? ?? '',
        slot: SessionSlot.fromJson(
          (json['slot'] as Map<String, dynamic>?) ?? const {},
        ),
        amount: (json['amount'] as num?)?.toDouble() ?? 0,
      );

  final String sessionId;
  final String status;
  final String bucket;
  final String statusLabel;
  final String service;
  final SessionSlot slot;
  final double amount;
}

/// One card on page 30 — **one booking, with its sessions under the arrow**
/// (client, 27-11-2026): *"on all bookings screen also it show multiple
/// cards of single customer make it like home screen"*.
///
/// The same fold page 24's request cards got the same morning. The API does
/// it, so the app never groups rows itself.
@immutable
class BookingGroup {
  const BookingGroup({
    required this.bookingId,
    required this.bookingCode,
    required this.client,
    required this.service,
    required this.status,
    required this.bucket,
    required this.statusLabel,
    required this.slot,
    required this.persons,
    required this.amount,
    required this.area,
    required this.sessionCount,
    required this.sessionId,
    required this.sessions,
    this.counts,
    this.overall,
  });

  factory BookingGroup.fromJson(Map<String, dynamic> json) {
    final sessions = ((json['sessions'] as List<dynamic>?) ?? const [])
        .whereType<Map<String, dynamic>>()
        .map(BookingGroupSession.fromJson)
        .toList();

    return BookingGroup(
      bookingId: json['bookingId'] as String? ?? '',
      bookingCode: json['bookingCode'] as String? ?? '',
      client: ClientRef.fromJson(
        (json['client'] as Map<String, dynamic>?) ?? const {},
      ),
      service: json['service'] as String? ?? '',
      status: json['status'] as String? ?? '',
      bucket: json['bucket'] as String? ?? 'pending',
      statusLabel: json['statusLabel'] as String? ?? '',
      // The card's own line is the newest session's slot, which is the first
      // one the API sends.
      slot: sessions.isEmpty
          ? const SessionSlot(
              date: '',
              time: '',
              clock: '',
              meridiem: '',
              range: '',
              durationMin: 0,
            )
          : sessions.first.slot,
      persons: (json['persons'] as num?)?.toInt() ?? 1,
      amount: (json['amount'] as num?)?.toDouble() ?? 0,
      area: json['area'] as String? ?? '',
      sessionCount: (json['sessionCount'] as num?)?.toInt() ?? sessions.length,
      sessionId: json['sessionId'] as String? ?? '',
      sessions: sessions,
      counts: SessionCounts.maybeFromJson(json['sessionCounts']),
      overall: BookingOverall.maybeFromJson(json['overall']),
    );
  }

  final String bookingId;
  final String bookingCode;
  final ClientRef client;
  final String service;
  final String status;
  final String bucket;
  final String statusLabel;
  final SessionSlot slot;
  final int persons;
  final double amount;
  final String area;
  final int sessionCount;

  /// What a tap on a single-session card opens.
  final String sessionId;
  final List<BookingGroupSession> sessions;

  /// Over the whole booking, not only the rows this tab matched. Both are
  /// null from an API older than 24-12-2026, and the card draws as it did.
  final SessionCounts? counts;
  final BookingOverall? overall;

  /// More than one session on the booking, even if this tab matched one.
  bool get isPackage => sessionCount > 1 || (counts?.total ?? 0) > 1;
}
