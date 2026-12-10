import '../../../../core/dates/app_date.dart';
import '../../../onboarding/presentation/widgets/emergency_contact_block.dart';
import '../../../onboarding/presentation/widgets/radius_slider.dart';
import '../../domain/instructor_profile.dart';
import 'edit_profile_controllers.dart';

/// Page 66's form: what it holds, what it refuses, and what it sends.
///
/// Split out of `edit_profile_screen.dart` on 01-12-2026, when the current
/// address and the emergency contact joined it — the screen was already at
/// 244 lines and three quarters of that was prefill, validation and body
/// building, none of which is widget work. The screen now owns the layout and
/// one of these.
class EditProfileForm {
  final c = EditProfileControllers();
  final errors = <String, String>{};

  String? gender;
  String? qualification;
  String? clientBand;
  String? iceRelation;
  DateTime? dob;

  /// Kilometres, within [RadiusSlider.minKm]-[RadiusSlider.maxKm].
  double radius = 10;

  /// The checkbox. Ticked, the current-address form is not shown and the API
  /// clears whatever was stored for it.
  bool sameAddress = true;

  void dispose() => c.dispose();

  /// Ticking the box drops the draft current address with it: the API clears
  /// the columns, so leaving text in the hidden form would resurrect it.
  void setSameAddress(bool value) {
    sameAddress = value;
    if (!value) return;
    c.current.clear();
    errors.removeWhere((key, _) => key.startsWith('current'));
  }

  void prefill(InstructorProfile profile) {
    final contact = profile.contact;
    c.name.text = profile.name;
    c.email.text = profile.email ?? '';
    c.bio.text = profile.bio ?? '';
    c.experience.text = profile.experienceYears > 0
        ? '${profile.experienceYears}'
        : '';
    c.institute.text = contact.institute ?? '';
    c.addressLine.text = contact.addressLine ?? '';
    c.landmark.text = contact.landmark ?? '';
    c.city.text = contact.city ?? '';
    c.state.text = contact.state ?? '';
    c.pincode.text = contact.pincode ?? '';

    sameAddress = contact.currentSameAsPermanent;
    // Only when it is a second address: while the box is ticked the API
    // returns the permanent address here, and copying that into the hidden
    // form would resurrect it the moment the box came off.
    if (!sameAddress) c.current.fill(contact.currentAddress);

    c.iceName.text = contact.emergencyContactName ?? '';
    iceRelation = contact.emergencyContactRelation;
    c.iceMobile.text = contact.emergencyContactMobile ?? '';

    gender = profile.gender;
    dob = profile.dob;
    // Clamped to the slider's own range: a profile saved under the old 1-30
    // slider may still hold 1-4 (03-12-2026).
    radius = (profile.travelRadiusKm ?? 10).toDouble().clamp(
      RadiusSlider.minKm,
      RadiusSlider.maxKm,
    );
    qualification = contact.qualification;
    clientBand = contact.clientsTrainedBand;
  }

  /// True when the form may be sent. [ownMobile] is the trainer's login
  /// number, which the emergency contact may not be.
  bool validate({required String ownMobile}) {
    errors.clear();

    if (c.name.text.trim().length < 2) errors['name'] = 'Enter your full name';

    final email = c.email.text.trim();
    if (email.isNotEmpty && !email.contains('@')) {
      errors['email'] = 'Enter a valid email address';
    }

    final years = int.tryParse(c.experience.text.trim());
    if (years == null || years < 0 || years > 60) {
      errors['experience'] = 'Enter years of experience';
    }

    if (c.addressLine.text.trim().isEmpty) {
      errors['addressLine'] = 'Enter your address';
    }
    if (c.city.text.trim().length < 2) errors['city'] = 'Enter your city';
    if (c.state.text.trim().length < 2) errors['state'] = 'Enter your state';

    final pin = c.pincode.text.trim();
    if (pin.isNotEmpty && !RegExp(r'^\d{6}$').hasMatch(pin)) {
      errors['pincode'] = 'PIN code must be 6 digits';
    }

    if (!sameAddress) c.current.validateInto(errors);

    validateEmergencyContact(
      name: c.iceName.text.trim(),
      relation: iceRelation,
      mobile: c.iceMobile.text.trim(),
      ownMobile: ownMobile,
      errors: errors,
    );

    return errors.isEmpty;
  }

  /// Blank clears a field, so every optional string goes as typed and the API
  /// turns a trimmed-to-nothing value into null. The exceptions are the
  /// fields whose DTO rule an empty string fails — `pincode`'s six digits,
  /// the emergency name's minimum length, the emergency mobile's ten digits —
  /// which are left out of the body instead.
  Map<String, dynamic> toBody() {
    final pin = c.pincode.text.trim();
    final email = c.email.text.trim();
    final iceName = c.iceName.text.trim();
    final iceMobile = c.iceMobile.text.trim();

    return {
      'name': c.name.text.trim(),
      'bio': c.bio.text.trim(),
      'experienceYears': int.parse(c.experience.text.trim()),
      'addressLine': c.addressLine.text.trim(),
      'landmark': c.landmark.text.trim(),
      'city': c.city.text.trim(),
      'state': c.state.text.trim(),
      if (pin.isNotEmpty) 'pincode': pin,
      if (email.isNotEmpty) 'email': email,
      'currentSameAsPermanent': sameAddress,
      if (!sameAddress) ...c.current.toBody(),
      if (iceName.isNotEmpty) 'emergencyContactName': iceName,
      if (iceRelation != null) 'emergencyContactRelation': iceRelation,
      if (iceMobile.isNotEmpty) 'emergencyContactMobile': iceMobile,
      'institute': c.institute.text.trim(),
      'travelRadiusKm': radius.round(),
      'gender': ?gender,
      'qualification': ?qualification,
      'clientsTrainedBand': ?clientBand,
      if (dob != null) 'dob': formatDdMmYyyy(dob!),
    };
  }
}
