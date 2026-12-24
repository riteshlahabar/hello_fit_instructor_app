import 'package:flutter/foundation.dart';

/// The Rules & Regulations as `GET /app/instructor/rules` returns them.
///
/// The text lives on the server, so HelloFit can change it without a new app.
@immutable
class TrainerRules {
  const TrainerRules({
    required this.version,
    required this.title,
    required this.notice,
    required this.rules,
    this.signedAt,
  });

  factory TrainerRules.fromJson(Map<String, dynamic> json) => TrainerRules(
    version: '${json['version']}',
    title: '${json['title']}',
    notice: json['notice'] as String? ?? '',
    rules: [for (final rule in json['rules'] as List? ?? const []) '$rule'],
    signedAt: json['signedAt'] as String?,
  );

  /// Sent back with the signature, so the server knows which text was read.
  final String version;
  final String title;

  /// The "sample text" line. Empty when there is nothing to say.
  final String notice;
  final List<String> rules;

  /// `dd-mm-yyyy HH:mm:ss`, or null while this version is not signed.
  final String? signedAt;

  bool get signed => signedAt != null;
}
