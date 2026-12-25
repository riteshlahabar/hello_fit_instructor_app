import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';

/// The signed-in person, as `POST /auth/otp/verify` returns them
/// (`AppSession` in `auth.service.ts`).
@immutable
class AppSession {
  const AppSession({
    required this.userId,
    required this.mobile,
    required this.roles,
    required this.isNewAccount,
    required this.hasInstructorProfile,
    required this.instructorOnboardingStage,
  });

  factory AppSession.fromJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>;
    return AppSession(
      userId: user['id'] as String,
      mobile: user['mobile'] as String,
      roles: (user['roles'] as List<dynamic>).map((r) => '$r').toList(),
      isNewAccount: user['isNewAccount'] as bool? ?? false,
      hasInstructorProfile: user['hasInstructorProfile'] as bool? ?? false,
      instructorOnboardingStage: user['instructorOnboardingStage'] as String?,
    );
  }

  final String userId;
  final String mobile;
  final List<String> roles;
  final bool isNewAccount;
  final bool hasInstructorProfile;

  /// Null until the person applies to teach. One of `APPLIED`,
  /// `DOCUMENTS_SUBMITTED`, `SCREENING_CALL`, `DEMO_SESSION`, `APPROVED`,
  /// `REJECTED`.
  final String? instructorOnboardingStage;

  bool get isInstructor => roles.contains('INSTRUCTOR');

  // There was a `needsApplication` getter here, gated on
  // `!hasInstructorProfile`. It was written when a first OTP login only ever
  // created a CUSTOMER; since 27-11-2026 the API creates an instructor stub on
  // the first `role: INSTRUCTOR` login, so that half was never true again and
  // a new number read as an existing trainer. Where someone lands is decided
  // from the profile itself — `landingRouteProvider` + `wizardResumeRoute`.
}

/// Whether the OTP was accepted and how long it lives.
@immutable
class OtpChallenge {
  const OtpChallenge({required this.sent, this.expiresAt, this.devCode});

  factory OtpChallenge.fromJson(Map<String, dynamic> json) => OtpChallenge(
    sent: json['sent'] as bool? ?? false,
    // A timestamp: `dd-mm-yyyy HH:mm:ss`, or the ISO the API still sends.
    expiresAt:
        parseApiDateTime(json['expiresAt']) ?? parseApiDate(json['expiresAt']),
    devCode: json['devCode'] as String?,
  );

  final bool sent;
  final DateTime? expiresAt;

  /// Only present when the API runs with `NODE_ENV=development`.
  final String? devCode;
}
