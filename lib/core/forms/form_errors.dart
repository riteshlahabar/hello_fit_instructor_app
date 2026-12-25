import 'dart:collection';

/// One form's validation messages, keyed by field.
///
/// A `Map`, so a validator writes into it and a field reads from it exactly as
/// with a plain one. What it adds is [labels] — every field's name, **in
/// screen order** — which is what makes "the first invalid field" and the
/// missing-fields box possible.
class FormErrors extends MapBase<String, String> {
  FormErrors(this.labels);

  /// Key to the name a person reads, top of the screen first.
  final Map<String, String> labels;

  final _messages = <String, String>{};

  @override
  String? operator [](Object? key) => _messages[key];

  @override
  void operator []=(String key, String value) => _messages[key] = value;

  @override
  void clear() => _messages.clear();

  @override
  String? remove(Object? key) => _messages.remove(key);

  /// Screen order, whatever order the validators ran in.
  @override
  Iterable<String> get keys => [
    ...labels.keys.where(_messages.containsKey),
    ..._messages.keys.where((key) => !labels.containsKey(key)),
  ];

  String? get firstInvalidKey => keys.firstOrNull;

  /// One line per miss: the field's name and its own message.
  List<String> get lines => [
    for (final MapEntry(:key, :value) in entries)
      labels.containsKey(key) ? '${labels[key]}: $value' : value,
  ];
}
