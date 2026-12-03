import 'package:flutter/foundation.dart';

/// One of the options on page 16's experience radio, as
/// `GET /app/instructor/experience-options` returns it (client, 02-12-2026).
///
/// The client gave these as four sentences, not as two fields — "0 to 2 years
/// with mandatory Personal Trainer certification" is one choice, so experience
/// and certification are never asked separately.
///
/// **Nothing about an option is written in Dart.** The label, the certificates
/// it makes mandatory and the share are rows in the server's
/// `settings.experience`, so the client can re-word or re-price them without
/// a release. → `state/pricing-rules.md`
@immutable
class ExperienceOption {
  const ExperienceOption({
    required this.key,
    required this.label,
    required this.certificates,
    required this.trainerSharePct,
  });

  factory ExperienceOption.fromJson(Map<String, dynamic> json) =>
      ExperienceOption(
        key: '${json['key']}',
        label: '${json['label']}',
        certificates: switch (json['certificates']) {
          final List<dynamic> list => list.map((e) => '$e').toList(),
          _ => const [],
        },
        trainerSharePct: (json['trainerSharePct'] as num?)?.toInt() ?? 0,
      );

  /// Stored in `InstructorProfile.experienceOption`; never shown to a person.
  final String key;

  /// The radio label, verbatim from the client's note.
  final String label;

  /// The `DocumentType` values this option turns on — and makes compulsory
  /// before the application can be submitted. One on the lower two options,
  /// two on the higher two.
  final List<String> certificates;

  /// What the trainer keeps, as a percent. The response deliberately carries
  /// **no** `commissionPct`: the platform's cut is not published to a trainer
  /// (`state/pricing-rules.md`), so there is nothing here to print by mistake.
  final int trainerSharePct;
}
