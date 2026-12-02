import 'package:flutter/foundation.dart';

/// One postal address — the shape `permanentAddress` and `currentAddress`
/// both arrive in (client, 01-12-2026).
///
/// The API resolves the pair before it answers: while the trainer's checkbox
/// is on, `currentAddress` **is** the permanent address rather than a block of
/// nulls. So the app never implements the fallback, and page 13 only has to
/// decide whether to show the second form.
@immutable
class AddressBlock {
  const AddressBlock({
    this.addressLine,
    this.landmark,
    this.city,
    this.state,
    this.pincode,
  });

  factory AddressBlock.fromJson(Map<String, dynamic>? json) => AddressBlock(
    addressLine: json?['addressLine'] as String?,
    landmark: json?['landmark'] as String?,
    city: json?['city'] as String?,
    state: json?['state'] as String?,
    pincode: json?['pincode'] as String?,
  );

  final String? addressLine;
  final String? landmark;
  final String? city;
  final String? state;
  final String? pincode;

  bool get isEmpty =>
      (addressLine ?? '').isEmpty &&
      (city ?? '').isEmpty &&
      (state ?? '').isEmpty;
}

/// Page 13's relation dropdown. The keys are what the API stores — the DTO
/// rejects anything else — and the values are what the trainer reads.
const emergencyRelations = {
  'SPOUSE': 'Spouse',
  'PARENT': 'Parent',
  'SIBLING': 'Sibling',
  'CHILD': 'Child',
  'FRIEND': 'Friend',
  'OTHER': 'Other',
};
