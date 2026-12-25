import 'dart:async';

import 'package:flutter/material.dart';

import '../../domain/service_location.dart';
import 'place_suggestion_list.dart';
import 'wizard_field.dart';

/// Page 18's one search box: type an area, city or PIN code and the matching
/// addresses drop down the way they do on Google Maps (client, 03-12-2026).
///
/// It replaced the three typed boxes — Area / Locality, City, PIN code — so
/// the provider never types a city or a PIN again: one tap fills all of them.
///
/// Three rules here are about **cost**, not looks. Google bills per
/// autocomplete session, so: nothing is sent under [_minChars], keystrokes are
/// held for [_debounce] before one call goes out, and a stale reply is dropped
/// rather than rendered ([_sequence]) so a fast typist cannot make an older
/// answer win.
///
/// How a suggestion row looks lives in `place_suggestion_list.dart`.
class PlaceSearchField extends StatefulWidget {
  const PlaceSearchField({
    super.key,
    required this.onSearch,
    required this.onPicked,
    this.error,
    this.anchor,
    this.enabled = true,
  });

  /// Runs one search. Returns null when the search could not be reached.
  final Future<List<PlaceSuggestion>?> Function(String query) onSearch;

  /// The tapped row. The field clears itself once this completes, ready for
  /// the next area.
  final Future<void> Function(PlaceSuggestion picked) onPicked;

  final String? error;
  final FocusNode? anchor;
  final bool enabled;

  @override
  State<PlaceSearchField> createState() => _PlaceSearchFieldState();
}

const _minChars = 3;
const _debounce = Duration(milliseconds: 350);

class _PlaceSearchFieldState extends State<PlaceSearchField> {
  final _controller = TextEditingController();
  Timer? _timer;

  List<PlaceSuggestion> _rows = const [];
  bool _searching = false;
  bool _saving = false;

  /// Guards against an out-of-order reply: only the newest search may render.
  int _sequence = 0;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _onChanged(String value) {
    _timer?.cancel();
    final query = value.trim();

    if (query.length < _minChars) {
      setState(() {
        _rows = const [];
        _searching = false;
      });
      return;
    }

    setState(() => _searching = true);
    _timer = Timer(_debounce, () => _run(query));
  }

  Future<void> _run(String query) async {
    final mine = ++_sequence;
    final rows = await widget.onSearch(query);
    if (!mounted || mine != _sequence) return;

    setState(() {
      _rows = rows ?? const [];
      _searching = false;
    });
  }

  Future<void> _pick(PlaceSuggestion row) async {
    setState(() => _saving = true);
    await widget.onPicked(row);
    if (!mounted) return;

    // Cleared whether the save succeeded or not: on success the area is now in
    // the list below, and on failure the message is there to read — in both
    // cases leaving the old query in the box invites a double add.
    _controller.clear();
    setState(() {
      _rows = const [];
      _saving = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return WizardField(
      label: 'SEARCH YOUR SERVICE AREAS',
      required: true,
      error: widget.error,
      anchor: widget.anchor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WizardInput(
            controller: _controller,
            hint: 'Search area, city or PIN code',
            enabled: widget.enabled && !_saving,
            onChanged: _onChanged,
          ),
          if (_searching || _saving) const PlaceSearchBusyRow(),
          if (_rows.isNotEmpty) PlaceSuggestionList(rows: _rows, onPick: _pick),
        ],
      ),
    );
  }
}
