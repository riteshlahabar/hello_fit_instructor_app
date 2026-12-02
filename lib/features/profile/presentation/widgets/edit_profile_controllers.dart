import 'package:flutter/material.dart';

import '../../../onboarding/presentation/widgets/address_controllers.dart';

/// The text controllers page 66's form owns, in one bag so the screen file
/// stays about saving rather than about a dozen `TextEditingController` lines.
///
/// The flat fields here are the **permanent** address and the rest of the
/// profile. The current address is an [AddressControllers] instead (client,
/// 01-12-2026), the same object page 13 uses, so the two screens cannot drift
/// on field names or validation.
class EditProfileControllers {
  final name = TextEditingController();
  final email = TextEditingController();
  final bio = TextEditingController();
  final institute = TextEditingController();
  final experience = TextEditingController();
  final addressLine = TextEditingController();
  final landmark = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pincode = TextEditingController();
  final locality = TextEditingController();
  final iceName = TextEditingController();
  final iceMobile = TextEditingController();

  final current = AddressControllers(prefix: 'current');

  List<TextEditingController> get all => [
    name,
    email,
    bio,
    institute,
    experience,
    addressLine,
    landmark,
    city,
    state,
    pincode,
    locality,
    iceName,
    iceMobile,
  ];

  void dispose() {
    for (final c in all) {
      c.dispose();
    }
    current.dispose();
  }
}

const genderLabels = {
  'FEMALE': 'Female',
  'MALE': 'Male',
  'OTHER': 'Non-binary',
  'UNDISCLOSED': 'Prefer not to say',
};
