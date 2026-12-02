import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/network/api_result.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../../profile/data/profile_providers.dart';
import '../../profile/domain/instructor_profile.dart';
import '../../profile/domain/upload_rules.dart';
import 'widgets/certification_rows.dart';
import 'widgets/document_row.dart';
import 'widgets/wizard_scaffold.dart';

/// Page 16 — Certifications & Documents. Step 5 of 6.
///
/// The rows are the API's own `onboarding.requiredDocuments`, not a list
/// hard-coded here: the policy lives in `settings.defaults.ts`. No profile
/// photo row (client, 26-11-2026) — page 12 already takes it.
///
/// **Certifications take more than one file** (client, 01-12-2026), so that
/// row is a [CertificationRows] list. Which types behave that way is also the
/// API's call — `onboarding.multiUploadDocuments` — because the upload route
/// appends for exactly those and replaces for the rest.
class DocumentsScreen extends ConsumerStatefulWidget {
  const DocumentsScreen({super.key, this.inWizard = true});

  /// False when the profile tab opened it — see [BankAccountScreen.inWizard].
  final bool inWizard;

  @override
  ConsumerState<DocumentsScreen> createState() => _State();
}

class _State extends ConsumerState<DocumentsScreen> {
  String _status = '';
  String? _busyType;

  static const _labels = {
    'ID_PROOF': 'Identity proof',
    'ADDRESS_PROOF': 'Address proof',
    'PAN': 'PAN card',
    'BANK_DETAILS': 'Bank details',
    'YOGA_CERTIFICATION': 'Certification',
    'POLICE_VERIFICATION': 'Police verification',
    'OTHER': 'Other document',
  };

  Future<void> _upload(String docType) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 2000,
      imageQuality: 90,
    );
    if (picked == null) return;

    setState(() {
      _busyType = docType;
      _status = '';
    });
    final result = await ref
        .read(profileControllerProvider.notifier)
        .uploadDocument(filePath: picked.path, docType: docType);
    if (!mounted) return;
    setState(() {
      _busyType = null;
      if (result case ApiFailure(:final message)) _status = message;
    });
  }

  Future<void> _delete(String id) async {
    final result = await ref
        .read(profileControllerProvider.notifier)
        .deleteDocument(id);
    if (!mounted) return;
    if (result case ApiFailure(:final message)) {
      setState(() => _status = message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider).value;
    final required = profile?.onboarding.requiredDocuments ?? const <String>[];
    final documents = profile?.documents ?? const <InstructorDocument>[];
    final uploads = profile?.onboarding.uploads ?? const UploadRules();
    // Single types fold to one row each; a multi-upload type is filtered out
    // of the whole list instead, because every one of its documents shows.
    final held = {for (final d in documents) d.docType: d};

    return WizardScaffold(
      stepLabel: widget.inWizard ? 'STEP 5 OF 6' : 'MY ACCOUNT',
      progress: widget.inWizard ? 5 / 6 : null,
      shellChrome: !widget.inWizard,
      title: 'Certifications &\nDocuments',
      sub:
          'Upload the documents we need to verify you before your profile '
          'goes live.',
      onBack: context.canPop() ? context.pop : null,
      onRefresh: () => ref.refresh(profileControllerProvider.future),
      children: [
        const WizardSectionLabel('REQUIRED DOCUMENTS'),
        for (final docType in required)
          if (uploads.takesMany(docType))
            CertificationRows(
              label: _labels[docType] ?? docType,
              documents: documents
                  .where((d) => d.docType == docType)
                  .toList(growable: false),
              maxCount: uploads.maxDocumentsPerType,
              busy: _busyType == docType,
              onAdd: () => _upload(docType),
              onDelete: _delete,
            )
          else
            DocumentRow(
              label: _labels[docType] ?? docType,
              document: held[docType],
              busy: _busyType == docType,
              onUpload: () => _upload(docType),
              onDelete: held[docType] == null
                  ? null
                  : () => _delete(held[docType]!.id),
            ),
        const SizedBox(height: 16),
        HFPrimaryButton(
          label: widget.inWizard ? 'SAVE & CONTINUE' : 'DONE',
          onPressed: () => widget.inWizard
              ? context.push('/onboarding/service-area')
              : context.pop(),
        ),
        SizedBox(
          height: 22,
          child: Center(
            child: Text(
              _status,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
