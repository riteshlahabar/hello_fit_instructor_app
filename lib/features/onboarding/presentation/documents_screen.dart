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
import '../domain/document_labels.dart';
import 'widgets/document_list.dart';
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
///
/// **Uploads only** (client, 03-12-2026). The experience radio that decided
/// these rows moved to page 14, where experience is now asked once: by the
/// time this screen opens the pick is stored, so `requiredDocuments` already
/// names the certificates the option makes compulsory.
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
  Set<String> _invalid = const {};
  final _keys = <String, GlobalKey>{};

  GlobalKey _keyFor(String docType) =>
      _keys.putIfAbsent(docType, GlobalKey.new);

  void _continue() {
    if (!widget.inWizard) {
      context.pop();
      return;
    }
    // Every required document before moving on (client, 10-12-2026);
    // police verification is optional, so the server never lists it here.
    final profile = ref.read(profileControllerProvider).value;
    final missing = profile?.onboarding.missingDocuments ?? const <String>[];
    if (missing.isNotEmpty) {
      setState(() {
        _invalid = missing.toSet();
        _status = 'Please upload: ${documentLabelList(missing)}';
      });
      final first = _keyFor(missing.first).currentContext;
      if (first != null) {
        Scrollable.ensureVisible(
          first,
          duration: const Duration(milliseconds: 300),
          alignment: 0.2,
        );
      }
      return;
    }
    context.push('/onboarding/service-area');
  }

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
      if (result.isSuccess) {
        _invalid = {..._invalid}..remove(docType);
        if (_invalid.isEmpty) _status = '';
      }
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

    return WizardScaffold(
      stepLabel: widget.inWizard ? 'STEP 5 OF 6' : 'MY ACCOUNT',
      progress: widget.inWizard ? 5 / 6 : null,
      shellChrome: !widget.inWizard,
      title: 'Certifications &\nDocuments',
      sub:
          'Upload the documents we need to verify you before your profile '
          'goes live.',
      onBack: context.canPop() ? context.pop : null,
      onRefresh: () => ref.read(profileControllerProvider.notifier).refresh(),
      children: [
        DocumentList(
          required: required,
          documents: documents,
          uploads: uploads,
          // Still asked: a trainer who reaches this screen without a pick —
          // an old profile deep-linked from the profile tab — would otherwise
          // see a certificate row the server has no requirement for yet.
          hasExperiencePick: profile?.experienceOption != null,
          busyType: _busyType,
          onUpload: _upload,
          onDelete: _delete,
          invalid: _invalid,
          keys: {
            for (final t in [...required, ...uploads.optionalDocuments])
              t: _keyFor(t),
          },
        ),
        const SizedBox(height: 16),
        HFPrimaryButton(
          label: widget.inWizard ? 'SAVE & CONTINUE' : 'DONE',
          onPressed: _continue,
        ),
        ConstrainedBox(
          // A minimum, not a fixed height: a refusal from the API can run to
          // more than one line and 22px clipped all but the first.
          constraints: const BoxConstraints(minHeight: 22),
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: HFColors.primary),
            ),
          ),
        ),
      ],
    );
  }
}
