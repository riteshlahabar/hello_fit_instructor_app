import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import 'auth_text_field.dart';
import 'mobile_field.dart';

/// Page 09's fields, laid out as the pack's `.form` grid: two columns, and the
/// wide fields spanning both.
///
/// Pure layout — every controller, error and tap comes from
/// `RegisterScreen`, which owns the state and does the submitting. Split out
/// only to keep both files inside the 200-line rule; there is no second caller
/// and it is not meant to have one.
class RegisterForm extends StatelessWidget {
  const RegisterForm({
    super.key,
    required this.firstName,
    required this.lastName,
    required this.email,
    required this.mobile,
    required this.errors,
    required this.termsAccepted,
    required this.onTermsChanged,
    required this.onFieldChanged,
    required this.onSubmit,
  });

  final TextEditingController firstName;
  final TextEditingController lastName;
  final TextEditingController email;
  final TextEditingController mobile;

  /// Keyed by field name — `firstName`, `lastName`, `email`, `mobile`,
  /// `terms`. A missing key means that field passed.
  final Map<String, String> errors;
  final bool termsAccepted;
  final ValueChanged<bool> onTermsChanged;

  /// Clears one field's error as soon as it is edited, so the red does not
  /// sit there while the person is fixing it.
  final ValueChanged<String> onFieldChanged;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: AuthTextField(
                label: 'First Name *',
                controller: firstName,
                hint: 'Asha',
                error: errors['firstName'],
                onChanged: (_) => onFieldChanged('firstName'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: AuthTextField(
                label: 'Last Name *',
                controller: lastName,
                hint: 'Rane',
                error: errors['lastName'],
                onChanged: (_) => onFieldChanged('lastName'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        AuthTextField(
          label: 'Email Address *',
          controller: email,
          hint: 'you@example.com',
          error: errors['email'],
          keyboardType: TextInputType.emailAddress,
          textCapitalization: TextCapitalization.none,
          onChanged: (_) => onFieldChanged('email'),
        ),
        const SizedBox(height: 12),
        const Text(
          'Mobile Number *',
          style: TextStyle(fontSize: 10, fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        MobileField(
          controller: mobile,
          hasError: errors.containsKey('mobile'),
          onChanged: (_) => onFieldChanged('mobile'),
          onSubmitted: (_) => onSubmit(),
        ),
        if (errors['mobile'] != null)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 2),
            child: Text(
              errors['mobile']!,
              style: const TextStyle(fontSize: 9, color: HFColors.primary),
            ),
          ),
        const SizedBox(height: 14),
        _Terms(
          accepted: termsAccepted,
          error: errors['terms'],
          onChanged: onTermsChanged,
        ),
      ],
    );
  }
}

/// `.checkrow` — the consent line. The checkbox gates the button and nothing
/// is stored: the PDF does not ask for a consent record, so one is not
/// invented (client's call if that changes).
class _Terms extends StatelessWidget {
  const _Terms({
    required this.accepted,
    required this.error,
    required this.onChanged,
  });

  final bool accepted;
  final String? error;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 22,
              height: 22,
              child: Checkbox(
                value: accepted,
                onChanged: (value) => onChanged(value ?? false),
                activeColor: HFColors.primary,
                side: BorderSide(
                  color: error != null
                      ? HFColors.primary
                      : const Color(0xFFB7A99C),
                ),
                materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                visualDensity: VisualDensity.compact,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: GestureDetector(
                onTap: () => onChanged(!accepted),
                child: const Text(
                  'I agree to the Terms & Conditions and Privacy Policy.',
                  style: TextStyle(
                    fontSize: 9,
                    height: 1.55,
                    color: Color(0xFF75695E),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (error != null)
          Padding(
            padding: const EdgeInsets.only(top: 5, left: 30),
            child: Text(
              error!,
              style: const TextStyle(fontSize: 9, color: HFColors.primary),
            ),
          ),
      ],
    );
  }
}
