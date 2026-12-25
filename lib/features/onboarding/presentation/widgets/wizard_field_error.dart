import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

/// The message under a field; nothing when there is none.
class WizardFieldError extends StatelessWidget {
  const WizardFieldError(this.message, {super.key});

  final String? message;

  @override
  Widget build(BuildContext context) => message == null
      ? const SizedBox.shrink()
      : Padding(
          padding: const EdgeInsets.only(top: 6, left: 2),
          child: Text(
            message!,
            style: const TextStyle(fontSize: 10, color: HFColors.primary),
          ),
        );
}

/// The box of the pack's inputs: 11px radius, beige unless told otherwise.
OutlineInputBorder wizardBorder({
  Color color = const Color(0xFFE8DCCF),
  double width = 1,
}) => OutlineInputBorder(
  borderRadius: BorderRadius.circular(11),
  borderSide: BorderSide(color: color, width: width),
);

/// Tells the control inside a `WizardField` that the field has an error.
class WizardInvalid extends InheritedWidget {
  const WizardInvalid({super.key, required this.value, required super.child});

  final bool value;

  /// The border at rest: red under an error, beige otherwise.
  static OutlineInputBorder restingBorder(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<WizardInvalid>()?.value ??
          false
      ? wizardBorder(color: HFColors.primary, width: 1.5)
      : wizardBorder();

  @override
  bool updateShouldNotify(WizardInvalid old) => old.value != value;
}
