import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../../profile/domain/instructor_profile.dart';
import '../../../profile/domain/upload_rules.dart';
import '../../domain/document_labels.dart';
import 'certification_rows.dart';
import 'document_row.dart';
import 'wizard_scaffold.dart';

/// The upload rows of page 16 — the API's own `onboarding.requiredDocuments`,
/// never a list written here: the policy lives in `settings.defaults.ts` and
/// since 02-12-2026 it is **per trainer**, widened by the experience option
/// they picked above these rows.
///
/// Split out of `documents_screen.dart` so the screen keeps only its two
/// writes and stays under the 200-line budget.
class DocumentList extends StatelessWidget {
  const DocumentList({
    super.key,
    required this.required,
    required this.documents,
    required this.uploads,
    required this.hasExperiencePick,
    required this.busyType,
    required this.onUpload,
    required this.onDelete,
  });

  /// Document types this trainer owes, in the policy's order.
  final List<String> required;
  final List<InstructorDocument> documents;
  final UploadRules uploads;

  /// False until the pick is saved — the KYC rows are everyone's, but the
  /// certificate rows are the option's, so the list is deliberately short of
  /// them and says so rather than looking complete.
  final bool hasExperiencePick;

  final String? busyType;
  final ValueChanged<String> onUpload;
  final ValueChanged<String> onDelete;

  @override
  Widget build(BuildContext context) {
    // Single types fold to one row each; a multi-upload type is filtered out
    // of the whole list instead, because every one of its documents shows.
    final held = {for (final d in documents) d.docType: d};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WizardSectionLabel('REQUIRED DOCUMENTS'),
        if (!hasExperiencePick)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Choose your experience above and the certificates it asks for '
              'will be added to this list.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: HFColors.muted,
              ),
            ),
          ),
        for (final docType in required)
          if (uploads.takesMany(docType))
            CertificationRows(
              label: documentLabel(docType),
              documents: documents
                  .where((d) => d.docType == docType)
                  .toList(growable: false),
              maxCount: uploads.maxDocumentsPerType,
              busy: busyType == docType,
              onAdd: () => onUpload(docType),
              onDelete: onDelete,
            )
          else
            DocumentRow(
              label: documentLabel(docType),
              document: held[docType],
              busy: busyType == docType,
              onUpload: () => onUpload(docType),
              onDelete: held[docType] == null
                  ? null
                  : () => onDelete(held[docType]!.id),
            ),
      ],
    );
  }
}
