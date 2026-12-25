import 'package:flutter/material.dart';

import '../../../profile/domain/profile_address.dart';

/// The five controllers one address needs, plus the API keys that address
/// writes to.
///
/// Page 13 asks for two addresses from 01-12-2026 (client) and they are the
/// same five fields twice over. One class with a [prefix] rather than ten
/// controllers on the screen and two near-identical validators: the permanent
/// address writes `addressLine`, the current one writes `currentAddressLine`,
/// and that spelling is the only difference between them.
class AddressControllers {
  AddressControllers({this.prefix = ''});

  /// `''` for the permanent address, `'current'` for the current one.
  final String prefix;

  final addressLine = TextEditingController();
  final landmark = TextEditingController();
  final city = TextEditingController();
  final state = TextEditingController();
  final pincode = TextEditingController();

  List<TextEditingController> get all => [
    addressLine,
    landmark,
    city,
    state,
    pincode,
  ];

  void dispose() {
    for (final c in all) {
      c.dispose();
    }
  }

  /// `addressLine` or `currentAddressLine` — the API key, and the key the
  /// error map uses, so a 400's `details` can light the right field.
  String key(String base) => prefix.isEmpty
      ? base
      : '$prefix${base[0].toUpperCase()}${base.substring(1)}';

  void fill(AddressBlock block) {
    addressLine.text = block.addressLine ?? '';
    landmark.text = block.landmark ?? '';
    city.text = block.city ?? '';
    state.text = block.state ?? '';
    pincode.text = block.pincode ?? '';
  }

  void clear() {
    for (final c in all) {
      c.clear();
    }
  }

  /// The PATCH body for this address. A field the trainer emptied is sent as
  /// `''`, which the API stores as NULL — that is how a landmark is removed.
  ///
  /// **PIN code is the exception**: its DTO rule is a six-digit regex, which
  /// an empty string fails, so a blank PIN is left out of the body rather than
  /// sent as `''`. Same reasoning as the original page 13.
  Map<String, String> toBody() {
    final pin = pincode.text.trim();
    return {
      key('addressLine'): addressLine.text.trim(),
      key('landmark'): landmark.text.trim(),
      key('city'): city.text.trim(),
      key('state'): state.text.trim(),
      if (pin.isNotEmpty) key('pincode'): pin,
    };
  }

  /// Client-side rules, matching the DTO so nobody has to submit to find out.
  /// Writes into [errors] under the same keys [key] produces.
  ///
  /// [pincodeRequired] is page 13's permanent address: resume sends an
  /// applicant without a PIN back there. Edit Profile leaves it optional.
  void validateInto(
    Map<String, String> errors, {
    bool pincodeRequired = false,
  }) {
    if (addressLine.text.trim().isEmpty) {
      errors[key('addressLine')] = 'Enter the address';
    }
    if (city.text.trim().length < 2) errors[key('city')] = 'Enter the city';
    if (state.text.trim().length < 2) errors[key('state')] = 'Enter the state';

    final pin = pincode.text.trim();
    if ((pincodeRequired || pin.isNotEmpty) &&
        !RegExp(r'^\d{6}$').hasMatch(pin)) {
      errors[key('pincode')] = 'PIN code must be 6 digits';
    }
  }
}
