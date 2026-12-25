import 'package:flutter/widgets.dart';

/// Where each field of a form sits, so a failed save can go to it.
///
/// One node per field, under the same keys as `FormErrors`. The node is a
/// marker around the field ([FieldAnchor]) and never takes focus itself: the
/// control inside it does, so a text box, a dropdown and an UPLOAD button all
/// work without handing a focus node down to each of them.
class FormAnchors {
  final _nodes = <String, FocusNode>{};

  FocusNode operator [](String key) =>
      _nodes.putIfAbsent(key, () => FocusNode(debugLabel: key));

  /// Scrolls the field into view, then focuses the first control inside it.
  /// In that order: focusing opens the keyboard, which moves the page too.
  Future<void> reveal(String key) async {
    final node = this[key];
    final context = node.context;
    if (context == null || !context.mounted) return;
    await Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      alignment: 0.1,
    );
    if (context.mounted) _firstControl(node)?.requestFocus();
  }

  static FocusNode? _firstControl(FocusNode node) {
    for (final child in node.children) {
      if (child.canRequestFocus) return child;
      if (_firstControl(child) case final inner?) return inner;
    }
    return null;
  }

  void dispose() {
    for (final node in _nodes.values) {
      node.dispose();
    }
  }
}

/// Marks [child] as the field [node] stands for. Null leaves it unmarked.
class FieldAnchor extends StatelessWidget {
  const FieldAnchor({super.key, required this.node, required this.child});

  final FocusNode? node;
  final Widget child;

  @override
  Widget build(BuildContext context) => node == null
      ? child
      : Focus(
          focusNode: node,
          canRequestFocus: false,
          skipTraversal: true,
          includeSemantics: false,
          child: child,
        );
}
