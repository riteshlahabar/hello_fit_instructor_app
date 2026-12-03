import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/tokens.dart';

/// `.phone-field` — a fixed +91 prefix beside a 10-digit input.
///
/// Was private to the retired page 07. Both doors need it now (page 06's only
/// field, page 09's `Mobile Number *`), so it moved here rather than being
/// copied — the two screens must validate and look identical on the one field
/// they share.
class MobileField extends StatelessWidget {
  const MobileField({
    super.key,
    required this.controller,
    required this.hasError,
    required this.onChanged,
    this.onSubmitted,
  });

  final TextEditingController controller;
  final bool hasError;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onSubmitted;

  /// The rule, matching `MOBILE_PATTERN` in the API's `auth.dto.ts`. Returns
  /// the message to show under the field, or null when it passes.
  static String? validate(String value) {
    if (value.isEmpty) return 'Enter your mobile number';
    if (value.length != 10) return 'Mobile number must be 10 digits';
    if (!RegExp(r'^[6-9]\d{9}$').hasMatch(value)) {
      return 'Enter a valid Indian mobile number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 56,
      decoration: BoxDecoration(
        color: HFColors.white,
        border: Border.all(
          color: hasError ? HFColors.primary : const Color(0xFFE8DCCF),
        ),
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        children: [
          Container(
            height: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: const BoxDecoration(
              border: Border(right: BorderSide(color: Color(0xFFE8DCCF))),
            ),
            child: const Center(
              child: Text(
                '🇮🇳  +91',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
          Expanded(
            child: TextField(
              controller: controller,
              keyboardType: TextInputType.phone,
              maxLength: 10,
              onChanged: onChanged,
              onSubmitted: onSubmitted,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                letterSpacing: .5,
              ),
              decoration: const InputDecoration(
                counterText: '',
                border: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(horizontal: 13),
                hintText: 'Enter 10-digit mobile number',
                hintStyle: TextStyle(fontSize: 13, color: Color(0xFF9A8C7E)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
