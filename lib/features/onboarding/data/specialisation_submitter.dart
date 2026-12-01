import '../../../core/network/api_result.dart';
import '../../offerings/data/offerings_providers.dart';
import '../../profile/data/profile_providers.dart';

/// Page 15's Save & Continue, which is two writes (client, 26-11-2026).
///
/// **Categories first, services second.** `specialisations` is what every
/// other surface reads to know what a trainer covers, and the services are a
/// narrowing inside it — so if the second write fails the first still stands
/// and the screen is re-enterable. The other order would leave a trainer
/// offering services in a category they are not listed under.
///
/// Services are **not** required. Categories are (the submit gate counts
/// `specialisations` among `missingProfileFields`); a trainer who has not yet
/// decided which services to take may pass with none, and the admin's own
/// assign dialog can set them later.
class SpecialisationSubmitter {
  const SpecialisationSubmitter(this._profile, this._offerings);

  final ProfileController _profile;
  final OfferingsController _offerings;

  /// Null on success, otherwise the message to show.
  Future<String?> submit({
    required List<String> categoryNames,
    required List<String> serviceIds,
  }) async {
    final saved = await _profile.save({'specialisations': categoryNames});
    if (saved case ApiFailure(:final message)) return message;

    final offered = await _offerings.save(serviceIds);
    if (offered case ApiFailure(:final message)) return message;

    return null;
  }
}
