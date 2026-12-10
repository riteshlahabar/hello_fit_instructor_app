import 'package:flutter/foundation.dart';

/// What the upload screens are allowed to accept, as the API publishes it
/// inside the `onboarding` block (client, 01-12-2026).
///
/// Page 12's sample-photo sheet prints the size cap and the accepted types,
/// and page 16 asks which rows take more than one file. Neither keeps its own
/// copy: `settings.defaults.ts` is the only place a limit is written down, and
/// a number typed into the app would be a number the server could refuse.
///
/// The fallbacks are the server's own defaults, used only when an older build
/// of the API answers without the block.
@immutable
class UploadRules {
  const UploadRules({
    this.photoMaxFileSizeMb = 10,
    this.photoMimeTypes = const ['image/jpeg', 'image/png', 'image/webp'],
    this.multiUploadDocuments = const ['YOGA_CERTIFICATION'],
    this.maxDocumentsPerType = 10,
    this.optionalDocuments = const [],
  });

  factory UploadRules.fromJson(Map<String, dynamic> json) {
    final photo = json['photo'] as Map<String, dynamic>?;
    return UploadRules(
      photoMaxFileSizeMb: (photo?['maxFileSizeMb'] as num?)?.toInt() ?? 10,
      photoMimeTypes: _strings(photo?['allowedMimeTypes'], const [
        'image/jpeg',
        'image/png',
        'image/webp',
      ]),
      multiUploadDocuments: _strings(json['multiUploadDocuments'], const [
        'YOGA_CERTIFICATION',
      ]),
      maxDocumentsPerType: (json['maxDocumentsPerType'] as num?)?.toInt() ?? 10,
      optionalDocuments: [
        for (final t in json['optionalDocuments'] as List<dynamic>? ?? const [])
          '$t',
      ],
    );
  }

  final int photoMaxFileSizeMb;
  final List<String> photoMimeTypes;
  final List<String> multiUploadDocuments;
  final int maxDocumentsPerType;

  /// Offered on page 16 but never compulsory — police verification
  /// (client, 10-12-2026).
  final List<String> optionalDocuments;

  bool takesMany(String docType) => multiUploadDocuments.contains(docType);

  /// `JPG, PNG or WEBP` — the sheet reads types, not mime strings.
  String get photoTypeLabel => photoMimeTypes
      .map((t) => t.split('/').last.toUpperCase())
      .map((t) => t == 'JPEG' ? 'JPG' : t)
      .join(', ');

  static List<String> _strings(dynamic value, List<String> fallback) =>
      switch (value) {
        final List<dynamic> list when list.isNotEmpty =>
          list.map((e) => '$e').toList(),
        _ => fallback,
      };
}
