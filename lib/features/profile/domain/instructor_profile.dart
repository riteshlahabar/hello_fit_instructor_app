import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import 'profile_contact.dart';
import 'instructor_document.dart';
import 'onboarding_status.dart';
export 'instructor_document.dart';
export 'onboarding_status.dart';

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
    this.mobile,
    this.gender,
    this.dob,
    this.travelRadiusKm,
    this.experienceOption,
    this.serviceAreaCount = 0,
    this.photoUrl,
    this.documentsError,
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
    mobile: json['mobile'] as String?,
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

  /// Why [documents] could not be read, when it could not: the list is then
  /// unknown, not empty. What is still owed is not affected — the server says
  /// that itself, in `onboarding.missingDocuments`.
  final String? documentsError;

  /// The address and professional-background columns (19 Nov 2026).
  final ProfileContact contact;

  /// A User column, flattened onto the own-profile response so page 66's box
  /// can show the address already on file (client, 20-11-2026). Like [mobile],
  /// only the profile read carries it.
  final String? email;

  /// The login number, also a User column. Only the profile read carries it;
  /// see [withDocuments] for the write routes.
  final String? mobile;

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

  /// The write routes answer without the documents, the login number or the
  /// email, so all three are carried over from the profile already held.
  InstructorProfile withDocuments(
    List<InstructorDocument> docs, {
    String? mobile,
    String? email,
    String? documentsError,
  }) => InstructorProfile(
    name: name,
    experienceYears: experienceYears,
    languages: languages,
    specialisations: specialisations,
    onboarding: onboarding,
    documents: docs,
    contact: contact,
    bio: bio,
    email: this.email ?? email,
    mobile: this.mobile ?? mobile,
    gender: gender,
    dob: dob,
    travelRadiusKm: travelRadiusKm,
    experienceOption: experienceOption,
    serviceAreaCount: serviceAreaCount,
    photoUrl: photoUrl,
    documentsError: documentsError,
  );
}

List<String> _strings(dynamic value) => switch (value) {
  final List<dynamic> list => list.map((e) => '$e').toList(),
  _ => const [],
};

String? _nonBlank(dynamic value) =>
    value is String && value.trim().isNotEmpty ? value : null;
