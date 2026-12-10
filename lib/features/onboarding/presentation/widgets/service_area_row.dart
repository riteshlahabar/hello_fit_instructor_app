import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';
import '../../domain/service_location.dart';

/// One saved service area, with its two row actions.
///
/// Split out of `service_area_list.dart` to keep both files inside the
/// 200-line rule. The list owns which rows exist and whether a write is in
/// flight; this is one row.
class ServiceAreaRow extends StatelessWidget {
  const ServiceAreaRow({
    super.key,
    required this.row,
    required this.busy,
    required this.removable,
    required this.onSetBase,
    required this.onRemove,
  });

  final ServiceLocation row;
  final bool busy;

  /// False on the last remaining row — at least one area is compulsory.
  final bool removable;

  final VoidCallback onSetBase;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.fromLTRB(12, 10, 6, 10),
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(
          color: row.isBase ? HFColors.statusBorder : HFColors.line,
        ),
        borderRadius: BorderRadius.circular(11),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 1),
            child: Icon(
              row.isBase ? Icons.home_rounded : Icons.location_on_outlined,
              size: 15,
              color: HFColors.primary,
            ),
          ),
          const SizedBox(width: 9),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (row.isBase) const _BasePill(),
                Text(
                  row.formattedAddress,
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: HFColors.ink,
                    height: 1.45,
                  ),
                ),
                if (_pincodeToShow(row) case final String pin) _Pincode(pin),
                if (!row.searchable) const _PendingNote(),
                if (!row.isBase) _SetAsBase(busy: busy, onTap: onSetBase),
              ],
            ),
          ),
          IconButton(
            // Disabled rather than hidden on the last row, so the provider can
            // see the action exists and the tooltip explains why it is off.
            onPressed: busy || !removable ? null : onRemove,
            iconSize: 17,
            visualDensity: VisualDensity.compact,
            tooltip: removable
                ? 'Remove this area'
                : 'You must serve at least one area',
            icon: const Icon(Icons.close_rounded),
            color: HFColors.muted,
          ),
        ],
      ),
    );
  }
}

class _SetAsBase extends StatelessWidget {
  const _SetAsBase({required this.busy, required this.onTap});

  final bool busy;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: GestureDetector(
        onTap: busy ? null : onTap,
        child: Text(
          'Set as base',
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w700,
            color: busy ? HFColors.taupe : HFColors.primary,
          ),
        ),
      ),
    );
  }
}

class _BasePill extends StatelessWidget {
  const _BasePill();

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 5),
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
      decoration: BoxDecoration(
        color: HFColors.statusBg,
        border: Border.all(color: HFColors.statusBorder),
        borderRadius: BorderRadius.circular(20),
      ),
      child: const Text(
        'BASE',
        style: TextStyle(
          fontSize: 8,
          fontWeight: FontWeight.w800,
          letterSpacing: .6,
          color: HFColors.statusTag,
        ),
      ),
    );
  }
}

/// Shown when admin has not seeded this area yet. Deliberately quiet — the
/// area is saved and the provider did nothing wrong; it simply will not come
/// up in customer search until the master has it.
class _PendingNote extends StatelessWidget {
  const _PendingNote();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: 4),
      child: Text(
        'Awaiting approval for customer search',
        style: TextStyle(fontSize: 9, color: HFColors.muted),
      ),
    );
  }
}

/// The PIN to print under the address, or null when Places returned none.
///
/// Google returns `postal_code` in the components but leaves the PIN out of
/// `formattedAddress` for most POI-level places, so a provider could not see
/// which PIN an area had been saved under. Shown **always** when there is one
/// (client, 04-12-2026), even where the address line already carries it — the
/// provider wants the PIN in the same place on every row, not sometimes.
String? _pincodeToShow(ServiceLocation row) {
  final pin = row.pincode?.trim();
  return pin == null || pin.isEmpty ? null : pin;
}

class _Pincode extends StatelessWidget {
  const _Pincode(this.pin);

  final String pin;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 2),
      child: Text(
        'PIN $pin',
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          letterSpacing: .3,
          color: HFColors.muted,
        ),
      ),
    );
  }
}
