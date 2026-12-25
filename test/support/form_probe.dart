import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/tokens.dart';

/// The text box whose hint is [hint].
Finder inputWith(String hint) => find.byWidgetPredicate(
  (w) => w is TextField && w.decoration?.hintText == hint,
);

bool hasFocus(WidgetTester tester, Finder input) => tester
    .state<EditableTextState>(
      find.descendant(of: input, matching: find.byType(EditableText)),
    )
    .widget
    .focusNode
    .hasFocus;

/// Whether the control in focus sits inside [area].
bool focusIsIn(WidgetTester tester, Finder area) {
  final focused = FocusManager.instance.primaryFocus?.context;
  return focused != null &&
      find
          .descendant(
            of: area,
            matching: find.byElementPredicate((e) => e == focused),
          )
          .evaluate()
          .isNotEmpty;
}

bool onScreen(WidgetTester tester, Finder finder) {
  final rect = tester.getRect(finder);
  return rect.top >= 0 && rect.bottom <= tester.view.physicalSize.height;
}

bool hasErrorBorder(WidgetTester tester, Finder input) =>
    tester
        .widget<TextField>(input)
        .decoration!
        .enabledBorder!
        .borderSide
        .color ==
    HFColors.primary;

/// The label [text] ends in a star of the app's red.
bool hasRedStar(WidgetTester tester, String text) {
  final label = tester.widget<Text>(find.text('$text *'));
  final star = (label.textSpan! as TextSpan).children!.single as TextSpan;
  return star.style!.color == HFColors.primary;
}
