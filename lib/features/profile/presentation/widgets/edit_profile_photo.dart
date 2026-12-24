import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../../onboarding/presentation/widgets/photo_picker_row.dart';
import '../../data/profile_providers.dart';
import '../../domain/upload_rules.dart';

/// Page 66's photo row — picks, uploads at once, and tells the truth about it.
///
/// The picked file is a preview only while it is on its way up. A refused
/// upload puts the previous photo back and shows the reason in the row itself
/// (client, 15-12-2026): it used to keep the new face on screen with the
/// error at the foot of a long form, so a failure read as a success.
class EditProfilePhoto extends ConsumerStatefulWidget {
  const EditProfilePhoto({
    super.key,
    required this.busy,
    required this.onBusy,
  });

  /// The whole form's busy flag — no upload while a save is running.
  final bool busy;
  final ValueChanged<bool> onBusy;

  @override
  ConsumerState<EditProfilePhoto> createState() => _State();
}

class _State extends ConsumerState<EditProfilePhoto> {
  File? _photo;
  String? _message;
  bool _failed = false;

  Future<void> _upload(String path) async {
    final previous = _photo;
    setState(() {
      _photo = File(path);
      _message = null;
    });
    widget.onBusy(true);

    final result = await ref
        .read(profileControllerProvider.notifier)
        .uploadDocument(filePath: path, docType: 'PHOTO');
    if (!mounted) return;

    setState(() {
      switch (result) {
        case ApiSuccess():
          _failed = false;
          _message = 'Photo updated';
        case ApiFailure(:final message):
          _failed = true;
          _photo = previous;
          _message = message;
      }
    });
    widget.onBusy(false);
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(profileControllerProvider).value;
    return PhotoPickerRow(
      file: _photo,
      photoUrl: profile?.photoUrl,
      message: _message,
      failed: _failed,
      busy: widget.busy,
      onPicked: _upload,
      rules: profile?.onboarding.uploads ?? const UploadRules(),
    );
  }
}
