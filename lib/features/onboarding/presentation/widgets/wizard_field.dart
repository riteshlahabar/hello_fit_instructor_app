import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/forms/form_anchors.dart';
import '../../../../core/theme/tokens.dart';
import 'wizard_field_error.dart';

/// `.field` — a 10px caps label over a 48px control, with the error message
/// under it (`frontend-conventions.md`: validate in the client, show the
/// message next to the field).
///
/// [required] draws the red star. [error] also reddens the border of the
/// control inside. [anchor] is what a failed save scrolls to.
class WizardField extends StatelessWidget {
  const WizardField({
    super.key,
    required this.label,
    required this.child,
    this.error,
    this.required = false,
    this.anchor,
  });

  final String label;
  final Widget child;
  final String? error;
  final bool required;
  final FocusNode? anchor;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: FieldAnchor(
        node: anchor,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text.rich(
              TextSpan(
                text: label,
                children: [
                  if (required)
                    const TextSpan(
                      text: ' *',
                      style: TextStyle(color: HFColors.primary),
                    ),
                ],
              ),
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 7),
            WizardInvalid(value: error != null, child: child),
            WizardFieldError(error),
          ],
        ),
      ),
    );
  }
}

/// The `input` of the pack: 48px tall, 11px radius, white, orange on focus.
class WizardInput extends StatelessWidget {
  const WizardInput({
    super.key,
    required this.controller,
    this.hint,
    this.keyboardType,
    this.maxLength,
    this.maxLines = 1,
    this.enabled = true,
    this.onChanged,
    this.inputFormatters,
  });

  final TextEditingController controller;
  final String? hint;
  final TextInputType? keyboardType;
  final int? maxLength;
  final int maxLines;
  final bool enabled;
  final ValueChanged<String>? onChanged;
  final List<TextInputFormatter>? inputFormatters;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      maxLines: maxLines,
      enabled: enabled,
      onChanged: onChanged,
      inputFormatters: inputFormatters,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: HFColors.ink,
      ),
      decoration: InputDecoration(
        counterText: '',
        hintText: hint,
        hintStyle: const TextStyle(fontSize: 11, color: Color(0xFFB2A69A)),
        filled: true,
        fillColor: enabled ? Colors.white : HFColors.soft,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: WizardInvalid.restingBorder(context),
        disabledBorder: wizardBorder(),
        focusedBorder: wizardBorder(color: HFColors.primary, width: 1.5),
      ),
    );
  }
}

/// The `select` of the pack, same box as [WizardInput].
class WizardDropdown<T> extends StatelessWidget {
  const WizardDropdown({
    super.key,
    required this.value,
    required this.items,
    required this.onChanged,
    this.hint,
  });

  final T? value;
  final Map<T, String> items;

  /// Null draws the box read-only, like a disabled [WizardInput].
  final ValueChanged<T?>? onChanged;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<T>(
      initialValue: items.containsKey(value) ? value : null,
      isExpanded: true,
      hint: hint == null
          ? null
          : Text(
              hint!,
              style: const TextStyle(fontSize: 11, color: Color(0xFFB2A69A)),
            ),
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w500,
        color: HFColors.ink,
      ),
      decoration: InputDecoration(
        filled: true,
        fillColor: onChanged == null ? HFColors.soft : Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        enabledBorder: WizardInvalid.restingBorder(context),
        disabledBorder: wizardBorder(),
        focusedBorder: wizardBorder(color: HFColors.primary, width: 1.5),
      ),
      items: [
        for (final entry in items.entries)
          DropdownMenuItem(value: entry.key, child: Text(entry.value)),
      ],
      onChanged: onChanged,
    );
  }
}
