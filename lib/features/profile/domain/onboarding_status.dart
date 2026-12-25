import 'package:flutter/foundation.dart';

import 'upload_rules.dart';

/// The `onboarding` block `instructor.service.ts` decorates every profile
/// response with — the checklist pages 21 and 22 render.
@immutable
class OnboardingStatus {
  const OnboardingStatus({
    required this.stage,
    required this.progressPercent,
    required this.requiredDocuments,
    required this.missingDocuments,
    required this.missingProfileFields,
    required this.codeOfConductAccepted,
    required this.canSubmit,
    required this.blockedBy,
    this.registered = false,
    this.uploads = const UploadRules(),
  });

  factory OnboardingStatus.fromJson(Map<String, dynamic> json) =>
      OnboardingStatus(
        stage: '${json['stage']}',
        progressPercent: (json['progressPercent'] as num?)?.toInt() ?? 0,
        requiredDocuments: _strings(json['requiredDocuments']),
        missingDocuments: _strings(json['missingDocuments']),
        missingProfileFields: _strings(json['missingProfileFields']),
        codeOfConductAccepted: json['codeOfConductAccepted'] as bool? ?? false,
        canSubmit: json['canSubmit'] as bool? ?? false,
        blockedBy: _strings(json['blockedBy']),
        registered: json['registered'] as bool? ?? false,
        uploads: UploadRules.fromJson(json),
      );

  final String stage;
  final int progressPercent;
  final List<String> requiredDocuments;
  final List<String> missingDocuments;
  final List<String> missingProfileFields;
  final bool codeOfConductAccepted;
  final bool canSubmit;
  final List<String> blockedBy;

  /// Whether registration itself is finished — the whole wizard through the
  /// document upload, not the OTP (client, 02-12-2026). Until it is true the
  /// person is a half-finished applicant, so sign-in resumes the wizard
  /// instead of opening the shell. The API stamps it on `POST submit`.
  final bool registered;

  /// The upload limits pages 12 and 16 obey, straight off the policy.
  final UploadRules uploads;

  /// `canSubmit` stays false until the code of conduct is accepted — but
  /// accepting it is the first half of pressing Submit, so gating the button
  /// on `canSubmit` deadlocks: the button can never run the code that unlocks
  /// the button. This is everything the applicant must finish on their own.
  bool get readyApartFromCodeOfConduct =>
      canSubmit || (missingDocuments.isEmpty && missingProfileFields.isEmpty);

  /// The code of conduct and the signature are the two controls on this same
  /// page, so listing them under "still needed" reads as a blocker with
  /// nowhere to go.
  List<String> get blockersToShow => [
    for (final reason in blockedBy)
      if (!reason.startsWith('Accept the code') &&
          !reason.startsWith('Sign the Rules'))
        reason,
  ];

  bool get isApproved => stage == 'APPROVED';
  bool get isRejected => stage == 'REJECTED';
}

List<String> _strings(dynamic value) => switch (value) {
  final List<dynamic> list => list.map((e) => '$e').toList(),
  _ => const [],
};
