import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/service_location.dart';

/// The dropdown under page 18's search box — Google's own two lines per row,
/// in the pack's field box.
///
/// Split out of `place_search_field.dart` to keep both files inside the
/// 200-line rule. That file owns the debounce, the sequence guard and the
/// controller; this one is only how a suggestion looks.
class PlaceSuggestionList extends StatelessWidget {
  const PlaceSuggestionList({
    super.key,
    required this.rows,
    required this.onPick,
  });

  final List<PlaceSuggestion> rows;
  final ValueChanged<PlaceSuggestion> onPick;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(top: 6),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: HFColors.line),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Column(
        children: [
          for (final (index, row) in rows.indexed)
            _SuggestionRow(
              row: row,
              first: index == 0,
              onTap: () => onPick(row),
            ),
        ],
      ),
    );
  }
}

class _SuggestionRow extends StatelessWidget {
  const _SuggestionRow({
    required this.row,
    required this.first,
    required this.onTap,
  });

  final PlaceSuggestion row;
  final bool first;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        decoration: BoxDecoration(
          border: first
              ? null
              : const Border(top: BorderSide(color: HFColors.line)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 1),
              child: Icon(
                Icons.location_on_outlined,
                size: 14,
                color: HFColors.primary,
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    row.primary,
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      color: HFColors.ink,
                    ),
                  ),
                  if (row.secondary.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        row.secondary,
                        style: const TextStyle(
                          fontSize: 10,
                          color: HFColors.muted,
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The one-line "Searching…" row, shown while a call is out or a pick saves.
class PlaceSearchBusyRow extends StatelessWidget {
  const PlaceSearchBusyRow({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 8, left: 2),
      child: Row(
        children: [
          SizedBox(
            width: 11,
            height: 11,
            child: CircularProgressIndicator(strokeWidth: 1.6),
          ),
          SizedBox(width: 8),
          Text(
            'Searching…',
            style: TextStyle(fontSize: 10, color: HFColors.muted),
          ),
        ],
      ),
    );
  }
}
