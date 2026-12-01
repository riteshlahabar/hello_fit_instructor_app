import 'package:flutter/foundation.dart';

/// One service this trainer has claimed, as `GET /app/instructor/services`
/// returns it (client, 26-11-2026).
///
/// **[approved] is the half the catalogue cannot tell you.** A trainer's own
/// pick is saved pending — spec 6.3, ops approves — so the screen has to show
/// which claims are live and which are waiting, or the trainer reads "saved"
/// as "published".
@immutable
class InstructorOffering {
  const InstructorOffering({
    required this.serviceId,
    required this.name,
    required this.categoryId,
    required this.approved,
  });

  final String serviceId;
  final String name;
  final String categoryId;
  final bool approved;

  factory InstructorOffering.fromJson(Map<String, dynamic> json) =>
      InstructorOffering(
        serviceId: json['serviceId'] as String? ?? '',
        name: json['name'] as String? ?? '',
        categoryId: json['categoryId'] as String? ?? '',
        approved: json['approved'] as bool? ?? false,
      );
}
