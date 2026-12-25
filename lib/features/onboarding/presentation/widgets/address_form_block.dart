import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/forms/form_anchors.dart';
import '../../../../core/theme/tokens.dart';
import 'address_controllers.dart';
import 'wizard_field.dart';

/// One address form — the five fields page 13 asks twice (client, 01-12-2026).
///
/// Country is deliberately absent, as it has been since 27-11-2026: HelloFit
/// is home-service in India, page 66 cannot edit it, and the PDF asks for it
/// nowhere.
class AddressFormBlock extends StatelessWidget {
  const AddressFormBlock({
    super.key,
    required this.controllers,
    required this.errors,
    this.hintPrefix = '',
    this.pincodeRequired = false,
    this.anchors,
  });

  final AddressControllers controllers;
  final Map<String, String> errors;

  /// Puts the address in the hint — "House / building, street and area"
  /// twice over reads as the same box repeated.
  final String hintPrefix;

  /// See [AddressControllers.validateInto].
  final bool pincodeRequired;
  final FormAnchors? anchors;

  String? _error(String base) => errors[controllers.key(base)];
  FocusNode? _anchor(String base) => anchors?[controllers.key(base)];

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        WizardField(
          label: 'ADDRESS',
          required: true,
          error: _error('addressLine'),
          anchor: _anchor('addressLine'),
          child: WizardInput(
            controller: controllers.addressLine,
            hint: '${hintPrefix}House / building, street and area',
            maxLines: 3,
          ),
        ),
        WizardField(
          label: 'LANDMARK',
          error: _error('landmark'),
          child: WizardInput(
            controller: controllers.landmark,
            hint: 'Nearby landmark',
          ),
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: WizardField(
                label: 'CITY',
                required: true,
                error: _error('city'),
                anchor: _anchor('city'),
                child: WizardInput(
                  controller: controllers.city,
                  hint: 'Enter city',
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: WizardField(
                label: 'STATE',
                required: true,
                error: _error('state'),
                anchor: _anchor('state'),
                child: WizardInput(
                  controller: controllers.state,
                  hint: 'Enter state',
                ),
              ),
            ),
          ],
        ),
        WizardField(
          label: 'PIN CODE',
          required: pincodeRequired,
          error: _error('pincode'),
          anchor: _anchor('pincode'),
          child: WizardInput(
            controller: controllers.pincode,
            hint: '6-digit PIN',
            keyboardType: TextInputType.number,
            maxLength: 6,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
          ),
        ),
      ],
    );
  }
}

/// "Current address is the same as my permanent address" — the checkbox that
/// decides whether the second [AddressFormBlock] is asked for at all.
class SameAsPermanentCheck extends StatelessWidget {
  const SameAsPermanentCheck({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () => onChanged(!value),
      child: Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: Row(
          children: [
            Checkbox(
              value: value,
              activeColor: HFColors.primary,
              visualDensity: VisualDensity.compact,
              onChanged: (v) => onChanged(v ?? false),
            ),
            const Expanded(
              child: Text(
                'My current address is the same as my permanent address',
                style: TextStyle(fontSize: 11, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
