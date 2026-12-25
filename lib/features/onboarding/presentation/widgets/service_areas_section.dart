import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/network/api_result.dart';
import '../../../../core/theme/tokens.dart';
import '../../data/service_location_providers.dart';
import '../../domain/service_location.dart';
import 'load_retry.dart';
import 'place_search_field.dart';
import 'service_area_list.dart';

/// The Google search box and the list of areas picked from it — the whole
/// "where you work" block (client, 03-12-2026).
///
/// **One widget for both screens that own these areas**: page 18 in the
/// registration wizard and page 66's Edit Profile. Written twice, the two
/// screens drift — the lesson already paid for on 27-11-2026 with the current
/// address and the emergency contact.
///
/// Each area is saved the moment it is tapped, so there is nothing here for a
/// host screen's Save button to send. What the host still owns is the one
/// rule across the whole block: that at least one area exists — hence
/// [error], which the host sets and this clears on a successful add.
class ServiceAreasSection extends ConsumerStatefulWidget {
  const ServiceAreasSection({
    super.key,
    required this.onStatus,
    this.error,
    this.anchor,
    this.enabled = true,
  });

  /// Where this block's messages go — the host already has one status line and
  /// two would be a second place to look for the same failure.
  final ValueChanged<String> onStatus;

  final String? error;
  final FocusNode? anchor;
  final bool enabled;

  @override
  ConsumerState<ServiceAreasSection> createState() =>
      ServiceAreasSectionState();
}

class ServiceAreasSectionState extends ConsumerState<ServiceAreasSection> {
  bool _busy = false;

  /// One autocomplete session per typing burst — Google bills by session, and
  /// a fresh token after each pick is what closes the previous one.
  String _session = _newSession();

  static String _newSession() => 'hf${DateTime.now().millisecondsSinceEpoch}';

  /// The areas currently held, so a host can check "at least one" on save
  /// without reading the provider itself.
  List<ServiceLocation> get areas =>
      ref.read(serviceLocationControllerProvider).value ?? const [];

  Future<List<PlaceSuggestion>?> _search(String query) async {
    final result = await ref
        .read(serviceLocationRepositoryProvider)
        .suggest(query, _session);

    switch (result) {
      case ApiSuccess(:final data):
        // Told apart on purpose: an empty list because no key is configured is
        // our problem to fix, not a provider typing the wrong thing.
        widget.onStatus(
          data.configured || data.rows.isNotEmpty
              ? ''
              : 'Address search is not set up yet. Please contact support.',
        );
        return data.rows;
      case ApiFailure(:final message):
        widget.onStatus(message);
        return null;
    }
  }

  Future<void> _add(PlaceSuggestion picked) async {
    final result = await ref
        .read(serviceLocationControllerProvider.notifier)
        .add(picked.placeId, _session);

    if (!mounted) return;
    // The picked place closes the billed session; the next burst opens one.
    setState(() => _session = _newSession());
    widget.onStatus(switch (result) {
      ApiSuccess() => '',
      ApiFailure(:final message) => message,
    });
  }

  Future<void> _write(
    Future<ApiResult<List<ServiceLocation>>> Function() call,
  ) async {
    setState(() => _busy = true);
    widget.onStatus('');
    final result = await call();
    if (!mounted) return;
    setState(() => _busy = false);
    if (result case ApiFailure(:final message)) widget.onStatus(message);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(serviceLocationControllerProvider);
    final rows = state.value ?? const <ServiceLocation>[];
    final enabled = widget.enabled && !_busy;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PlaceSearchField(
          onSearch: _search,
          onPicked: _add,
          error: widget.error,
          anchor: widget.anchor,
          enabled: enabled,
        ),
        if (state.isLoading && rows.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 18),
            child: Center(
              child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 1.8),
              ),
            ),
          )
        else if (state.error case final error?)
          LoadRetry(
            error: error,
            onRetry: () => ref.invalidate(serviceLocationControllerProvider),
          )
        else
          ServiceAreaList(
            rows: rows,
            busy: _busy,
            onSetBase: (row) => _write(
              () => ref
                  .read(serviceLocationControllerProvider.notifier)
                  .setBase(row.id),
            ),
            onRemove: (row) => _write(
              () => ref
                  .read(serviceLocationControllerProvider.notifier)
                  .remove(row.id),
            ),
          ),
        if (rows.isNotEmpty && !state.hasError) const _Counted(),
      ],
    );
  }
}

/// The reassurance that nothing is waiting on Save — each area went up when it
/// was tapped, and a provider who backs out of the screen keeps them.
class _Counted extends StatelessWidget {
  const _Counted();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 2, left: 2),
      child: Text(
        'Areas are saved as you add them.',
        style: TextStyle(fontSize: 9, color: HFColors.muted),
      ),
    );
  }
}
