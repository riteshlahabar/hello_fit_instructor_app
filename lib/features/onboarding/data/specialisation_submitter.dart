import '../../../core/network/api_result.dart';
import '../../profile/data/profile_providers.dart';

/// Page 15's Save & Continue — **one** write since 01-12-2026 (client).
///
/// It was two: the categories, then `PUT /app/instructor/services` with the
/// services the trainer had ticked. The service picker is gone — "it will be
/// the choice of admin which service provided" — so the app no longer claims
/// any offering, and `OfferingsController.save` has no caller in the wizard.
///
/// Kept as a class rather than folded back into the screen: the screen is
/// about the tiles, and if a second write ever returns it belongs here.
class SpecialisationSubmitter {
  const SpecialisationSubmitter(this._profile);

  final ProfileController _profile;

  /// Null on success, otherwise the message to show.
  Future<String?> submit({required List<String> categoryNames}) async {
    final saved = await _profile.save({'specialisations': categoryNames});
    if (saved case ApiFailure(:final message)) return message;
    return null;
  }
}
