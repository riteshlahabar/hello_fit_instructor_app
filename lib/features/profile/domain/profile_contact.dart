import 'package:flutter/foundation.dart';

import 'profile_address.dart';

/// The address and professional-background half of a provider's profile — the
/// columns added for the onboarding wizard on 19 Nov 2026
/// (`InstructorContactDto` on the API side).
///
/// Grouped rather than flattened onto [InstructorProfile] so neither file
/// grows a dozen more fields, and so a screen that only edits this half takes
/// one object.
@immutable
class ProfileContact {
  const ProfileContact({
    this.addressLine,
    this.landmark,
    this.city,
    this.state,
    this.pincode,
    this.country,
    this.currentSameAsPermanent = true,
    this.currentAddress = const AddressBlock(),
    this.emergencyContactName,
    this.emergencyContactRelation,
    this.emergencyContactMobile,
    this.qualification,
    this.institute,
    this.clientsTrainedBand,
    this.serviceLocality,
  });

  factory ProfileContact.fromJson(Map<String, dynamic> json) => ProfileContact(
    addressLine: json['addressLine'] as String?,
    landmark: json['landmark'] as String?,
    city: json['city'] as String?,
    state: json['state'] as String?,
    pincode: json['pincode'] as String?,
    country: json['country'] as String?,
    currentSameAsPermanent: json['currentSameAsPermanent'] as bool? ?? true,
    currentAddress: AddressBlock.fromJson(
      json['currentAddress'] as Map<String, dynamic>?,
    ),
    emergencyContactName: json['emergencyContactName'] as String?,
    emergencyContactRelation: json['emergencyContactRelation'] as String?,
    emergencyContactMobile: json['emergencyContactMobile'] as String?,
    qualification: json['qualification'] as String?,
    institute: json['institute'] as String?,
    clientsTrainedBand: json['clientsTrainedBand'] as String?,
    serviceLocality: json['serviceLocality'] as String?,
  );

  /// **Permanent** postal address (page 13). These six columns kept their
  /// names when the pair was introduced on 01-12-2026, so every surface
  /// already reading them stayed correct.
  final String? addressLine;
  final String? landmark;
  final String? city;
  final String? state;
  final String? pincode;
  final String? country;

  /// The checkbox, and the address it governs. When the box is ticked the API
  /// returns the permanent address here too — see [AddressBlock].
  final bool currentSameAsPermanent;
  final AddressBlock currentAddress;

  /// Who to call if something happens during a session (01-12-2026). Ops-only
  /// — no customer surface is given these.
  final String? emergencyContactName;
  final String? emergencyContactRelation;
  final String? emergencyContactMobile;

  /// Professional background (page 14).
  final String? qualification;
  final String? institute;
  final String? clientsTrainedBand;

  /// Where they work (page 18).
  final String? serviceLocality;
}
