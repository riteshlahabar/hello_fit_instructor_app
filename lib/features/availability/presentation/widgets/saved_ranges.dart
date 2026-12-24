import 'package:flutter/material.dart';

import '../../../../core/dates/app_date.dart';
import '../../../../core/theme/tokens.dart';
import '../../../../core/widgets/hf_card.dart';
import '../../domain/availability_models.dart';

/// The ranges already saved, each with its own delete.
///
/// **Ranges add up** (client, 02-12-2026): a day covered by two of them is
/// bookable in both windows, and a new save never replaces these. So each one
/// is removable as a unit — that is what `rangeId` is for.
class SavedRanges extends StatelessWidget {
  const SavedRanges({
    super.key,
    required this.ranges,
    required this.gap,
    required this.canEdit,
    required this.busy,
    required this.onDelete,
  });

  final List<AvailabilityRange> ranges;

  /// The trainer's one gap, in force on every range. Null from an older API.
  final int? gap;
  final bool canEdit;
  final bool busy;
  final ValueChanged<AvailabilityRange> onDelete;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (gap case final minutes?)
          Padding(
            padding: const EdgeInsets.only(left: 2, bottom: 8),
            child: Text(
              'Gap between slots: $minutes min',
              style: const TextStyle(fontSize: 10, color: HFColors.muted),
            ),
          ),
        for (final range in ranges)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HFCard(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          range.span,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          range.weekdayLabels.join(' · '),
                          style: const TextStyle(
                            fontSize: 10,
                            color: HFColors.muted,
                          ),
                        ),
                        const SizedBox(height: 6),
                        for (final slot in range.slots)
                          Text(
                            '${slot.startTime} – ${slot.endTime}',
                            style: const TextStyle(
                              fontSize: 10,
                              height: 1.6,
                              color: HFColors.ink,
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      onPressed: busy ? null : () => onDelete(range),
                      icon: const Icon(Icons.delete_outline_rounded, size: 18),
                      color: HFColors.statusTag,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Remove ${range.span}',
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

/// The dates the admin has blocked inside this month, each undoable here —
/// `DELETE /app/instructor/availability/overrides/:id`.
class BlockedDaysList extends StatelessWidget {
  const BlockedDaysList({
    super.key,
    required this.days,
    required this.canEdit,
    required this.busy,
    required this.onUnblock,
  });

  final List<BlockedDay> days;
  final bool canEdit;
  final bool busy;
  final ValueChanged<BlockedDay> onUnblock;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        for (final day in days)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: HFCard(
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      [
                        if (day.date != null) formatDdMmYyyy(day.date!),
                        if (day.reason case final reason?
                            when reason.trim().isNotEmpty)
                          reason.trim(),
                      ].join(' · '),
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  if (canEdit)
                    IconButton(
                      onPressed: busy ? null : () => onUnblock(day),
                      icon: const Icon(Icons.undo_rounded, size: 18),
                      color: HFColors.statusTag,
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Unblock',
                    ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
