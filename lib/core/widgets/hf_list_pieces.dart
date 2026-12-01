import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// What a count tile is counting, which is what gives it its colour.
///
/// The three tints are `HFStatusPill`'s own, so a trainer reads the same
/// colour as the same meaning wherever it appears.
enum HFTileTint {
  /// A plain total — grey. Nothing is owed and nothing is finished.
  neutral(HFColors.tileNeutralBg, HFColors.tileNeutralInk),

  /// Confirmed, completed, done — green.
  ok(HFColors.tileOkBg, HFColors.tileOkInk),

  /// Still to happen or still owed an answer — orange.
  warn(HFColors.tileWarnBg, HFColors.tileWarnInk);

  const HFTileTint(this.background, this.ink);

  final Color background;
  final Color ink;
}

/// `.summary` / `.stats` — the row of small count tiles above a list.
///
/// **[tints] is opt-in** (client, 27-11-2026). Pages 30 and 39 were asked for
/// in colour; Dashboard and Earnings draw this same widget and were not, so
/// colour is passed in by the screen that wants it rather than applied here.
/// One tint per tile, in the same order; a shorter list leaves the rest plain.
class HFCountTiles extends StatelessWidget {
  const HFCountTiles({super.key, required this.tiles, this.tints = const []});

  final List<(String value, String label)> tiles;
  final List<HFTileTint> tints;

  HFTileTint? _tintAt(int index) =>
      index < tints.length ? tints[index] : null;

  @override
  Widget build(BuildContext context) {
    // `IntrinsicHeight`, because `stretch` on its own asks the tiles for an
    // infinite height inside a scroll view: the row has no bounded cross axis
    // there, and three tiles must still end level whatever their label wraps
    // to.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (index, tile) in tiles.indexed) ...[
            if (index > 0) const SizedBox(width: 7),
            Expanded(
              child: _Tile(
                value: tile.$1,
                label: tile.$2,
                tint: _tintAt(index),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// One tile. Plain with no tint, so Dashboard and Earnings are unchanged.
class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, this.tint});

  final String value;
  final String label;
  final HFTileTint? tint;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(9, 9, 9, 10),
      decoration: BoxDecoration(
        color: tint?.background ?? HFColors.soft,
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            value,
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
              height: 1.1,
              color: tint?.ink ?? HFColors.ink,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: const TextStyle(fontSize: 9, color: HFColors.muted),
          ),
        ],
      ),
    );
  }
}

/// `.filters` — the horizontally scrolling chip row.
class HFFilterChips<T> extends StatelessWidget {
  const HFFilterChips({
    super.key,
    required this.values,
    required this.labelOf,
    required this.selected,
    required this.onSelect,
  });

  final List<T> values;
  final String Function(T) labelOf;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
        children: [
          for (final value in values) ...[
            if (value != values.first) const SizedBox(width: 6),
            _Chip(
              label: labelOf(value),
              active: value == selected,
              onTap: () => onSelect(value),
            ),
          ],
        ],
      ),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.active, required this.onTap});

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: active ? HFColors.primary : HFColors.white,
          border: Border.all(color: active ? HFColors.primary : HFColors.line),
          borderRadius: BorderRadius.circular(HFRadius.pill),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w600,
            color: active ? Colors.white : HFColors.muted,
          ),
        ),
      ),
    );
  }
}

/// `.empty` — the dashed "nothing here" panel every list page carries.
class HFEmptyPanel extends StatelessWidget {
  const HFEmptyPanel({super.key, required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 26),
      decoration: BoxDecoration(
        color: HFColors.white,
        border: Border.all(color: HFColors.taupe, style: BorderStyle.solid),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 11, color: HFColors.muted),
      ),
    );
  }
}
