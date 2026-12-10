import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/service_location.dart';
import 'service_area_row.dart';

/// The areas the provider has added, under page 18's search box.
///
/// One row per area, the base one first with its `BASE` pill. Row actions are
/// the two the client asked for — **Set as base** and **Remove ×** — and they
/// live in `service_area_row.dart`.
class ServiceAreaList extends StatelessWidget {
  const ServiceAreaList({
    super.key,
    required this.rows,
    required this.onSetBase,
    required this.onRemove,
    this.busy = false,
  });

  final List<ServiceLocation> rows;
  final ValueChanged<ServiceLocation> onSetBase;
  final ValueChanged<ServiceLocation> onRemove;

  /// True while a write is in flight — both actions are blocked so two taps
  /// cannot race the base pill onto two different rows.
  final bool busy;

  @override
  Widget build(BuildContext context) {
    if (rows.isEmpty) return const _Empty();

    return Column(
      children: [
        for (final row in rows)
          ServiceAreaRow(
            row: row,
            busy: busy,
            onSetBase: () => onSetBase(row),
            onRemove: () => onRemove(row),
            // The last one standing cannot go: at least one area is required.
            removable: rows.length > 1,
          ),
      ],
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      decoration: BoxDecoration(
        color: HFColors.soft,
        border: Border.all(color: HFColors.line),
        borderRadius: BorderRadius.circular(11),
      ),
      child: const Text(
        'No areas added yet. Search above and tap an address to add it.',
        textAlign: TextAlign.center,
        style: TextStyle(fontSize: 10, color: HFColors.muted, height: 1.5),
      ),
    );
  }
}
