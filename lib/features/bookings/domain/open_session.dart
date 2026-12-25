import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import 'booking_models.dart';

/// A session the trainer has started and not ended yet.
@immutable
class OpenSession {
  const OpenSession({
    required this.sessionId,
    required this.client,
    required this.service,
    required this.slot,
    required this.endsAt,
  });

  /// Null when the row has no end the app can read: with no end there is no
  /// moment to remind at.
  static OpenSession? fromJson(Map<String, dynamic> json) {
    final endsAt = parseApiDateTime(json['endsAt']);
    if (endsAt == null) return null;

    return OpenSession(
      sessionId: json['sessionId'] as String? ?? '',
      client: ClientRef.fromJson(
        (json['client'] as Map<String, dynamic>?) ?? const {},
      ),
      service: json['service'] as String? ?? '',
      slot: SessionSlot.fromJson(
        (json['slot'] as Map<String, dynamic>?) ?? const {},
      ),
      endsAt: endsAt,
    );
  }

  final String sessionId;
  final ClientRef client;
  final String service;
  final SessionSlot slot;

  /// The scheduled end, as an instant.
  final DateTime endsAt;
}

/// `GET /app/instructor/bookings/open`: the sessions, oldest first, and how
/// often to remind about one that is past its end. The API sets the interval.
@immutable
class OpenSessions {
  const OpenSessions({required this.rows, required this.remindEvery});

  static const empty = OpenSessions(
    rows: [],
    remindEvery: Duration(minutes: 30),
  );

  final List<OpenSession> rows;
  final Duration remindEvery;
}
