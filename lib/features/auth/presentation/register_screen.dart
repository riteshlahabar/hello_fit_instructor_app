import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/network/api_result.dart';
import '../../../core/widgets/hf_primary_button.dart';
import '../data/auth_providers.dart';
import '../domain/auth_attempt.dart';
import 'widgets/auth_footer_link.dart';
import 'widgets/auth_scaffold.dart';
import 'widgets/mobile_field.dart';
import 'widgets/register_form.dart';

/// Page 09 — Trainer Registration. `POST /auth/otp/send` with
/// `intent: REGISTER`, then page 08 verifies and the account is created.
///
/// The name and email are **not** sent with the OTP: they travel with the
/// verify, so nothing is written for a number that never proves it owns the
/// phone. Page 09's Password / Confirm Password are dropped — sign-in is OTP
/// only (client, 03-12-2026).
class RegisterScreen extends ConsumerStatefulWidget {
  const RegisterScreen({super.key});

  @override
  ConsumerState<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends ConsumerState<RegisterScreen> {
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _email = TextEditingController();
  final _mobile = TextEditingController();

  final Map<String, String> _errors = {};
  bool _terms = false;
  String _status = '';
  bool _busy = false;

  @override
  void dispose() {
    for (final c in [_firstName, _lastName, _email, _mobile]) {
      c.dispose();
    }
    super.dispose();
  }

  /// Every field, checked together, so one tap reports everything that is
  /// wrong rather than one failure at a time.
  Map<String, String> _validate() {
    final errors = <String, String>{};

    void name(String key, String label, String value) {
      if (value.isEmpty) {
        errors[key] = 'Enter your $label';
      } else if (!RegExp(r"^[A-Za-z][A-Za-z .'-]*$").hasMatch(value)) {
        errors[key] =
            '${label[0].toUpperCase()}${label.substring(1)} '
            'can only contain letters';
      }
    }

    name('firstName', 'first name', _firstName.text.trim());
    name('lastName', 'last name', _lastName.text.trim());

    final email = _email.text.trim();
    if (email.isEmpty) {
      errors['email'] = 'Enter your email address';
    } else if (!RegExp(r'^[^@\s]+@[^@\s.]+\.[^@\s]+$').hasMatch(email)) {
      errors['email'] = 'Enter a valid email address';
    }

    final mobile = MobileField.validate(_mobile.text.trim());
    if (mobile != null) errors['mobile'] = mobile;

    if (!_terms) {
      errors['terms'] = 'Please accept the Terms & Conditions to continue';
    }

    return errors;
  }

  Future<void> _submit() async {
    final errors = _validate();
    setState(() {
      _errors
        ..clear()
        ..addAll(errors);
      _status = '';
    });
    if (errors.isNotEmpty) return;

    final mobile = _mobile.text.trim();
    setState(() => _busy = true);
    final result = await ref
        .read(authControllerProvider.notifier)
        .sendOtp(mobile, intent: AuthIntent.register);
    if (!mounted) return;
    setState(() => _busy = false);

    switch (result) {
      case ApiSuccess(:final data):
        if (data.devCode != null) {
          setState(() => _status = 'Dev code: ${data.devCode}');
        }
        context.push(
          '/login/otp',
          extra: AuthAttempt(
            mobile: mobile,
            intent: AuthIntent.register,
            registration: RegistrationInput(
              firstName: _firstName.text.trim(),
              lastName: _lastName.text.trim(),
              email: _email.text.trim().toLowerCase(),
            ),
          ),
        );

      // ACCOUNT_ALREADY_REGISTERED is shown on the mobile field, which is the
      // one that collided, and the Login link is right below it.
      case ApiFailure(:final code, :final message):
        setState(() {
          if (code == 'ACCOUNT_ALREADY_REGISTERED') {
            _errors['mobile'] = message;
          } else {
            _status = message;
          }
        });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      step: 1,
      icon: Icons.person_add_alt_1_rounded,
      eyebrow: 'JOIN THE HELLOFIT COMMUNITY',
      headline: 'CREATE YOUR',
      headlineAccent: 'TRAINER ACCOUNT.',
      sub:
          'Set up your account to start building your fitness business with '
          'HelloFit.',
      onBack: context.canPop() ? context.pop : null,
      children: [
        RegisterForm(
          firstName: _firstName,
          lastName: _lastName,
          email: _email,
          mobile: _mobile,
          errors: _errors,
          termsAccepted: _terms,
          onTermsChanged: (value) => setState(() {
            _terms = value;
            _errors.remove('terms');
          }),
          onFieldChanged: (key) {
            if (_errors.containsKey(key)) setState(() => _errors.remove(key));
          },
          onSubmit: _submit,
        ),
        const SizedBox(height: 18),
        HFPrimaryButton(
          label: 'CREATE ACCOUNT',
          busy: _busy,
          onPressed: _submit,
        ),
        const SizedBox(height: 10),
        SizedBox(
          height: 18,
          child: Center(
            child: Text(
              _status,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 10, color: Color(0xFF75695E)),
            ),
          ),
        ),
        AuthFooterLink(
          question: 'Already registered?',
          action: 'Login',
          onTap: () => context.go('/login'),
        ),
      ],
    );
  }
}
