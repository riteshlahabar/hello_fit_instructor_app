import 'package:flutter/foundation.dart';

import '../../../core/dates/app_date.dart';
import '../../../core/network/api_result.dart';
import '../../profile/data/profile_providers.dart';

/// The outcome of page 12's Save & Continue.
@immutable
class SubmitOutcome {
  const SubmitOutcome({this.message, this.photoFailed = false});

  static const ok = SubmitOutcome();

  /// What to show. Null means the screen may advance.
  final String? message;

  /// True when the profile itself was saved and only the photo failed, so the
  /// screen can let the next press through instead of trapping the applicant.
  final bool photoFailed;

  bool get canAdvance => message == null;
}

/// Page 12's Save & Continue is up to three calls, and the order is the point.
///
/// `POST /app/instructor/apply` has to land first: it is the only
/// `/app/instructor/*` route a CUSTOMER token may touch, and it is what grants
/// INSTRUCTOR. [ProfileController.apply] re-mints the token straight after, so
/// the date-of-birth PATCH and the photo upload — both `@Roles('INSTRUCTOR')`
/// — are legal by the time they run. Doing any of it earlier is a FORBIDDEN.
class CreateProfileSubmitter {
  const CreateProfileSubmitter(this._controller);

  final ProfileController _controller;

  Future<SubmitOutcome> submit({
    required bool isNew,
    required String name,
    String? email,
    String? gender,
    DateTime? dob,
    String? photoPath,
  }) async {
    final written = isNew
        ? await _controller.apply(name: name, gender: gender)
        : await _controller.save({
            'name': name,
            'gender': ?gender,
            'email': ?email,
            if (dob != null) 'dob': formatDdMmYyyy(dob),
          });
    if (written case ApiFailure(:final message)) {
      return SubmitOutcome(message: message);
    }

    // `ApplyAsInstructorDto` carries neither a date of birth nor an email —
    // it is name, gender and experience — so both follow in **one** PATCH.
    // Two calls would mean an address accepted and a date refused, or the
    // reverse, with no way to tell which half landed.
    if (isNew && (dob != null || email != null)) {
      final patched = await _controller.save({
        'email': ?email,
        if (dob != null) 'dob': formatDdMmYyyy(dob),
      });
      if (patched case ApiFailure(:final message)) {
        return SubmitOutcome(message: message);
      }
    }

    // The photo is a KYC document, and `POST /app/instructor/documents` needs
    // the profile to exist — which is why the picker only holds the file and
    // the send happens here, last.
    if (photoPath != null) {
      final uploaded = await _controller.uploadDocument(
        filePath: photoPath,
        docType: 'PHOTO',
      );
      if (uploaded case ApiFailure(:final message)) {
        return SubmitOutcome(message: message, photoFailed: true);
      }
    }

    return SubmitOutcome.ok;
  }
}
