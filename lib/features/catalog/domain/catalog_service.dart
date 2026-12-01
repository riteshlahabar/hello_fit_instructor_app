import 'package:flutter/foundation.dart';

/// One sellable service off the public `GET /services?categoryId=`.
///
/// Page 15 shows these under each category the trainer ticked, so they can say
/// which they actually deliver (client, 26-11-2026).
///
/// **[basePrice] stays a string.** It is a Postgres `Decimal`, so the API sends
/// `"800"` — parsing it to a double here would invite arithmetic the app has no
/// business doing: admin sets every price and the trainer only reads it.
@immutable
class CatalogService {
  const CatalogService({
    required this.id,
    required this.name,
    required this.categoryId,
    required this.durationMin,
    required this.basePrice,
    this.description,
  });

  final String id;
  final String name;
  final String categoryId;
  final int durationMin;
  final String basePrice;
  final String? description;

  factory CatalogService.fromJson(Map<String, dynamic> json) {
    final category = json['category'] as Map<String, dynamic>?;
    return CatalogService(
      id: json['id'] as String? ?? '',
      name: json['name'] as String? ?? '',
      categoryId: category?['id'] as String? ?? '',
      durationMin: (json['durationMin'] as num?)?.toInt() ?? 0,
      basePrice: '${json['basePrice'] ?? ''}',
      description: json['description'] as String?,
    );
  }

  /// `60 min · ₹800` — the tile's second line.
  String get meta => '$durationMin min · ₹$basePrice';
}
