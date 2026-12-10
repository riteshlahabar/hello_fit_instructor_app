import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';

/// One uploaded KYC or certificate file.
///
/// Split out of `instructor_profile.dart` (10-12-2026) to keep that file under
/// 200 lines; it re-exports this one, so no import changed.
@immutable
class InstructorDocument {
  const InstructorDocument({
    required this.id,
    required this.docType,
    required this.verified,
    this.number,
    this.expiryDate,
  });

  factory InstructorDocument.fromJson(Map<String, dynamic> json) =>
      InstructorDocument(
        id: json['id'] as String,
        docType: '${json['docType']}',
        verified: json['verifiedAt'] != null,
        number: json['number'] as String?,
        expiryDate: parseApiDate(json['expiryDate']),
      );

  final String id;
  final String docType;
  final bool verified;
  final String? number;
  final DateTime? expiryDate;
}
