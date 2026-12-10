import 'package:flutter/foundation.dart';

import 'profile_completion.dart';

export 'profile_completion.dart';

/// Where the trainer's profile stands in the approval gate
/// (`InstructorService.approvedAt`, spec 6.5).
enum VerificationState { pending, approved, rejected }

/// One tile in the "Your overview" grid.
@immutable
class OverviewMetric {
  const OverviewMetric({
    required this.title,
    required this.value,
    required this.caption,
  });

  final String title;
  final String value;
  final String caption;
}

/// A session on today's timeline.
@immutable
class ScheduleEntry {
  const ScheduleEntry({
    required this.time,
    required this.meridiem,
    required this.service,
    required this.clientLine,
    required this.status,
  });

  final String time;
  final String meridiem;
  final String service;
  final String clientLine;
  final String status;
}

/// One session inside a request card — a row of the opened card.
///
/// [requestId] is the `Assignment` accept and reject answer; [sessionId] is
/// what Review opens page 32 for. They are different rows and both are
/// needed, so neither is derived from the other.
@immutable
class RequestSessionPreview {
  const RequestSessionPreview({
    required this.requestId,
    required this.sessionId,
    required this.service,
    required this.date,
    required this.range,
  });

  final String requestId;
  final String sessionId;
  final String service;

  /// `dd-mm-yyyy`, straight off the API — hard rule 4.
  final String date;

  /// `07:30 AM – 08:30 AM`.
  final String range;
}

/// A booking request waiting on the trainer (spec 4.7).
///
/// **One per booking, not per session** (client, 27-11-2026): a package is
/// offered session by session, so the card is the customer and [sessions]
/// are the sessions under it. [title] is the client's name; the arrow on
/// the card opens [sessions], and each row reviews itself.
///
/// [sessionId] is the first session of the group, kept so a card with an
/// empty [sessions] list still has something for Review to open.
@immutable
class BookingRequestPreview {
  const BookingRequestPreview({
    required this.initials,
    required this.title,
    required this.subtitle,
    this.sessionId = '',
    this.sessions = const [],
  });

  final String initials;
  final String title;
  final String subtitle;
  final String sessionId;
  final List<RequestSessionPreview> sessions;
}

/// Everything the dashboard renders, in one immutable value.
@immutable
class DashboardSummary {
  const DashboardSummary({
    required this.greeting,
    required this.trainerName,
    required this.verification,
    required this.metrics,
    required this.schedule,
    required this.requests,
    this.profileCompletion,
  });

  final String greeting;
  final String trainerName;
  final VerificationState verification;
  final List<OverviewMetric> metrics;
  final List<ScheduleEntry> schedule;
  final List<BookingRequestPreview> requests;

  /// The ring's numbers. **Nullable, and null is not zero**: an API build that
  /// predates the block, or a profile row that vanished, means "do not report
  /// completion" — the card is left out rather than drawn at 0%.
  final ProfileCompletion? profileCompletion;
}
