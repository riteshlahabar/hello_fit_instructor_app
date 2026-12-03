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
import '../data/experience_options_providers.dart';
import '../domain/experience_option.dart';
import 'widgets/document_list.dart';
import 'widgets/experience_section.dart';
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
/// **The experience radio sits above the rows** (client, 02-12-2026) and is
/// what decides them: one of four options, each naming the certificates it
/// makes compulsory. Saved on tap, because `requiredDocuments` widens only
/// once the server knows the pick — see [ExperienceRadio].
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
  bool _savingExperience = false;
  String _experienceError = '';

  /// The pick is compulsory — the API says so too (`missingProfileFields`
  /// carries `experience`, so `POST submit` refuses without it). Stopping here
  /// is kinder than letting the applicant fill two more pages first.
  void _continue() {
    if (!widget.inWizard) {
      context.pop();
      return;
    }
    if (ref.read(profileControllerProvider).value?.experienceOption == null) {
      setState(
        () => _experienceError =
            'Choose your experience — it decides which certificates you '
            'must upload.',
      );
      return;
    }
    context.push('/onboarding/service-area');
  }

  /// Saves the pick, then lets the controller's own state update redraw the
  /// rows: the PATCH answers with the decorated profile, so the widened
  /// `requiredDocuments` arrives with the write and costs no second call.
  Future<void> _pickExperience(ExperienceOption option) async {
    setState(() {
      _savingExperience = true;
      _status = '';
      _experienceError = '';
    });
    final result = await ref
        .read(profileControllerProvider.notifier)
        .save({'experienceOption': option.key});
    if (!mounted) return;
    setState(() {
      _savingExperience = false;
      if (result case ApiFailure(:final message)) _status = message;
    });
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
      // Both: the profile carries the pick and the rows, the options list is
      // the setting behind the radio and can change without a release.
      onRefresh: () async {
        ref.invalidate(experienceOptionsProvider);
        await ref.read(profileControllerProvider.notifier).refresh();
      },
      children: [
        ExperienceSection(
          selectedKey: profile?.experienceOption,
          busy: _savingExperience,
          error: _experienceError,
          onPick: _pickExperience,
        ),
        const SizedBox(height: 6),
        DocumentList(
          required: required,
          documents: documents,
          uploads: uploads,
          hasExperiencePick: profile?.experienceOption != null,
          busyType: _busyType,
          onUpload: _upload,
          onDelete: _delete,
        ),
        const SizedBox(height: 16),
        HFPrimaryButton(
          label: widget.inWizard ? 'SAVE & CONTINUE' : 'DONE',
          busy: _savingExperience,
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
