import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import 'profile_contact.dart';
import 'upload_rules.dart';
import 'instructor_document.dart';
export 'instructor_document.dart';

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

/// The trainer's own profile, as `GET /app/instructor/profile` returns it.
@immutable
class InstructorProfile {
  const InstructorProfile({
    required this.name,
    required this.experienceYears,
    required this.languages,
    required this.specialisations,
    required this.onboarding,
    required this.documents,
    required this.contact,
    this.bio,
    this.email,
    this.gender,
    this.dob,
    this.travelRadiusKm,
    this.experienceOption,
    this.serviceAreaCount = 0,
    this.photoUrl,
  });

  factory InstructorProfile.fromJson(
    Map<String, dynamic> json, {
    List<InstructorDocument> documents = const [],
  }) => InstructorProfile(
    name: '${json['name']}',
    experienceYears: (json['experienceYears'] as num?)?.toInt() ?? 0,
    languages: _strings(json['languages']),
    specialisations: _strings(json['specialisations']),
    onboarding: OnboardingStatus.fromJson(
      (json['onboarding'] as Map<String, dynamic>?) ?? const {},
    ),
    contact: ProfileContact.fromJson(json),
    documents: documents,
    bio: json['bio'] as String?,
    email: json['email'] as String?,
    gender: json['gender'] as String?,
    dob: parseApiDate(json['dob']),
    travelRadiusKm: (json['travelRadiusKm'] as num?)?.toInt(),
    experienceOption: json['experienceOption'] as String?,
    serviceAreaCount: (json['serviceAreaCount'] as num?)?.toInt() ?? 0,
    photoUrl: _nonBlank(json['photoUrl']),
  );

  final String name;
  final int experienceYears;
  final List<String> languages;
  final List<String> specialisations;
  final OnboardingStatus onboarding;
  final List<InstructorDocument> documents;

  /// The address and professional-background columns (19 Nov 2026).
  final ProfileContact contact;

  /// A User column, flattened onto the own-profile response so page 66's box
  /// can show the address already on file (client, 20-11-2026).
  final String? email;

  final String? bio;
  final String? gender;
  final DateTime? dob;
  final int? travelRadiusKm;

  /// Which of the four page-16 experience options the trainer picked (client,
  /// 02-12-2026). Null until they do — and null on every trainer who
  /// registered before that date, so resume sends them back to page 16.
  ///
  /// A key, never shown to a person: the label lives in the API's
  /// `settings.experience` list, and what the pick is worth is the admin's
  /// business at verification -> `state/pricing-rules.md`.
  final String? experienceOption;

  /// How many service areas the provider has picked on page 18 (client,
  /// 03-12-2026). A count, not the rows: the areas are their own route and
  /// their own controller, and all the resume rule needs is whether there is
  /// at least one — the question `contact.serviceLocality` answered before the
  /// areas became a table of their own.
  ///
  /// Zero when the field is absent, which is what a write route's response
  /// looks like: `PATCH /profile` does not count them, so a 0 from one of
  /// those means "not reported", and the resume rule only ever runs against a
  /// full profile read.
  final int serviceAreaCount;

  /// The public link the API stamps on the profile when page 12's PHOTO is
  /// uploaded. Null until then — the header and drawer fall back to initials.
  final String? photoUrl;

  /// "Tejas Joshi" -> "TJ". One letter when there is only one word.
  String get initials {
    final words = name.trim().split(RegExp(r'\s+'));
    if (words.isEmpty || words.first.isEmpty) return '?';
    final last = words.length > 1 && words.last.isNotEmpty ? words.last[0] : '';
    return (words.first[0] + last).toUpperCase();
  }

  InstructorProfile withDocuments(List<InstructorDocument> docs) =>
      InstructorProfile(
        name: name,
        experienceYears: experienceYears,
        languages: languages,
        specialisations: specialisations,
        onboarding: onboarding,
        documents: docs,
        contact: contact,
        bio: bio,
        email: email,
        gender: gender,
        dob: dob,
        travelRadiusKm: travelRadiusKm,
        experienceOption: experienceOption,
        serviceAreaCount: serviceAreaCount,
        photoUrl: photoUrl,
      );
}

List<String> _strings(dynamic value) => switch (value) {
  final List<dynamic> list => list.map((e) => '$e').toList(),
  _ => const [],
};

String? _nonBlank(dynamic value) =>
    value is String && value.trim().isNotEmpty ? value : null;
