// Page 18's service areas — what the Google search returns, and what a saved
// area looks like coming back from the API (client, 03-12-2026).

/// One row of the search dropdown, as Google's own two lines.
class PlaceSuggestion {
  const PlaceSuggestion({
    required this.placeId,
    required this.primary,
    required this.secondary,
  });

  factory PlaceSuggestion.fromJson(Map<String, dynamic> json) =>
      PlaceSuggestion(
        placeId: json['placeId'] as String? ?? '',
        primary: json['primary'] as String? ?? '',
        secondary: json['secondary'] as String? ?? '',
      );

  /// Bold first line — "Kothrud".
  final String primary;

  /// Grey second line — "Pune, Maharashtra, India".
  final String secondary;

  final String placeId;
}

/// One area the provider has saved.
class ServiceLocation {
  const ServiceLocation({
    required this.id,
    required this.formattedAddress,
    required this.isBase,
    required this.searchable,
    this.area,
    this.city,
    this.pincode,
  });

  factory ServiceLocation.fromJson(Map<String, dynamic> json) =>
      ServiceLocation(
        id: json['id'] as String? ?? '',
        formattedAddress: json['formattedAddress'] as String? ?? '',
        isBase: json['isBase'] as bool? ?? false,
        searchable: json['searchable'] as bool? ?? false,
        area: json['area'] as String?,
        city: json['city'] as String?,
        pincode: json['pincode'] as String?,
      );

  final String id;

  /// The whole line, PIN code included when Google returned one.
  final String formattedAddress;

  /// The one the travel radius is measured from — carries the `BASE` pill.
  final bool isBase;

  /// False when admin has not seeded this area yet, which is when customer
  /// search cannot surface the provider for it. Shown as a quiet note, not an
  /// error: the provider did nothing wrong.
  final bool searchable;

  final String? area;
  final String? city;
  final String? pincode;

  /// Parses the list every route on this screen answers with.
  static List<ServiceLocation> listFrom(dynamic data) => switch (data) {
    final List<dynamic> rows =>
      rows
          .map((e) => ServiceLocation.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    _ => const [],
  };
}
