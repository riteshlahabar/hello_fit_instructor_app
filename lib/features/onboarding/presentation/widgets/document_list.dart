import 'package:flutter/material.dart';

import '../../../../core/forms/form_anchors.dart';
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
/// Every required row carries a red asterisk; `onboarding.optionalDocuments`
/// (police verification, client 10-12-2026) follow under their own label.
/// [invalid] is what SAVE & CONTINUE found empty; [anchors] let the
/// screen go to the first of them.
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
    this.invalid = const {},
    required this.anchors,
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
  final Set<String> invalid;
  final FormAnchors anchors;

  @override
  Widget build(BuildContext context) {
    final optional = uploads.optionalDocuments
        .where((t) => !required.contains(t))
        .toList(growable: false);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const WizardSectionLabel('REQUIRED DOCUMENTS'),
        if (!hasExperiencePick)
          const Padding(
            padding: EdgeInsets.only(bottom: 12),
            child: Text(
              'Choose your experience on the Professional Details step and '
              'the certificates it asks for will be added to this list.',
              style: TextStyle(
                fontSize: 11,
                height: 1.5,
                color: HFColors.muted,
              ),
            ),
          ),
        for (final docType in required) _row(docType, isRequired: true),
        if (optional.isNotEmpty) ...[
          const SizedBox(height: 8),
          const WizardSectionLabel('OPTIONAL DOCUMENTS'),
          for (final docType in optional) _row(docType, isRequired: false),
        ],
      ],
    );
  }

  /// Single types fold to one row each; a multi-upload type lists every one
  /// of its documents.
  Widget _row(String docType, {required bool isRequired}) => FieldAnchor(
    node: anchors[docType],
    child: _rows(docType, isRequired: isRequired),
  );

  Widget _rows(String docType, {required bool isRequired}) {
    final error = invalid.contains(docType);

    if (uploads.takesMany(docType)) {
      return CertificationRows(
        label: documentLabel(docType),
        documents: documents
            .where((d) => d.docType == docType)
            .toList(growable: false),
        maxCount: uploads.maxDocumentsPerType,
        busy: busyType == docType,
        onAdd: () => onUpload(docType),
        onDelete: onDelete,
        required: isRequired,
        error: error,
      );
    }

    InstructorDocument? held;
    for (final d in documents) {
      if (d.docType == docType) held = d;
    }
    return DocumentRow(
      label: documentLabel(docType),
      document: held,
      busy: busyType == docType,
      onUpload: () => onUpload(docType),
      onDelete: held == null ? null : () => onDelete(held!.id),
      required: isRequired,
      hint: documentHint(docType),
      error: error,
    );
  }
}
