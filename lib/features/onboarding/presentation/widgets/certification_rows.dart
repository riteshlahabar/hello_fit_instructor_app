import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/domain/instructor_profile.dart';
import 'document_row.dart';

/// The certification rows on page 16 — a **list**, not one row (client,
/// 01-12-2026: "for uploading multiple certification only for
/// certification").
///
/// Every other required document keeps its single row with REPLACE, because a
/// provider has one PAN and one police verification. A trainer collects
/// certificates over a career, so this type grows: each one gets its own row
/// and its own delete, and ADD sits at the foot of the list until the cap.
///
/// The cap comes from the API (`onboarding.maxDocumentsPerType`) — the server
/// refuses the one past it, and this only stops the trainer reaching for it.
class CertificationRows extends StatelessWidget {
  const CertificationRows({
    super.key,
    required this.label,
    required this.documents,
    required this.maxCount,
    required this.busy,
    required this.onAdd,
    required this.onDelete,
    this.required = false,
    this.error = false,
  });

  final bool required;
  final bool error;
  final String label;

  /// The documents of this type, newest first as the API lists them.
  final List<InstructorDocument> documents;

  final int maxCount;
  final bool busy;
  final VoidCallback onAdd;
  final ValueChanged<String> onDelete;

  bool get _full => documents.length >= maxCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (documents.isEmpty)
          DocumentRow(
            label: label,
            document: null,
            busy: busy,
            onUpload: onAdd,
            onDelete: null,
            required: required,
            error: error,
          )
        else
          for (final (index, document) in documents.indexed)
            DocumentRow(
              // Numbered rather than repeating "Certification" four times —
              // the rows are otherwise indistinguishable in the list.
              label: '$label ${index + 1}',
              document: document,
              busy: false,
              onUpload: null,
              onDelete: document.verified ? null : () => onDelete(document.id),
              required: required && index == 0,
            ),
        if (documents.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 9),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${documents.length} of $maxCount uploaded',
                    style: const TextStyle(fontSize: 10, color: HFColors.muted),
                  ),
                ),
                if (busy)
                  const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                else
                  TextButton.icon(
                    onPressed: _full ? null : onAdd,
                    icon: const Icon(Icons.add_rounded, size: 15),
                    label: Text(
                      _full ? 'LIMIT REACHED' : 'ADD ANOTHER',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    style: TextButton.styleFrom(
                      foregroundColor: HFColors.primary,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      visualDensity: VisualDensity.compact,
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}
