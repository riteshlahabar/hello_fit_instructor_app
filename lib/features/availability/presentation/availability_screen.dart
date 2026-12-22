import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/api_result.dart';
import '../../../core/widgets/hf_card.dart';
import '../../../core/widgets/hf_list_pieces.dart';
import '../../shell/presentation/widgets/trainer_page.dart';
import '../data/availability_providers.dart';
import '../domain/availability_models.dart';
import '../domain/availability_month.dart';
import '../domain/range_draft.dart';
import '../domain/range_rules.dart';
import 'draft_editing.dart';
import 'widgets/availability_form.dart';
import 'widgets/confirm_remove.dart';
import 'widgets/month_calendar.dart';
import 'widgets/saved_ranges.dart';
import 'widgets/session_break_field.dart';

part 'availability_actions.dart';

/// Page 67 — Availability Management (PDF §4.6 / US-P07), reached from page
/// 65's *Availability & Locations* row and from the page-24 ring.
///
/// One mechanism: a From date, a To date, the weekdays inside it and its time
/// slots (client, 02-12-2026). Weekly, monthly and a single date are that same
/// save at different widths, so a preset fills the To date and nothing else.
///
/// The calendar above is the **read-back** — green dots on the days a saved
/// range covers, computed by the API because that is the same rule the
/// customer's slot grid applies.
///
/// A trainer whose application is still pending may read this screen and not
/// write it: `canEdit` comes back false and the form is left out rather than
/// posting into a 403.
class AvailabilityScreen extends ConsumerStatefulWidget {
  const AvailabilityScreen({super.key, this.asTab = false});

  /// True as the shell's fifth tab (client, 10-12-2026): the body only, since
  /// the shell owns the header, drawer and tab bar. False on the
  /// `/profile/availability` route, which keeps its own [TrainerPage] frame.
  final bool asTab;

  @override
  ConsumerState<AvailabilityScreen> createState() => _State();
}

class _State extends ConsumerState<AvailabilityScreen>
    with _AvailabilityActions {
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(availabilityControllerProvider);
    final month = ref.watch(availabilityMonthProvider);

    final rows = switch (state) {
      AsyncData(:final value) => _rows(value, month),
      AsyncError(:final error) => [
        HFEmptyPanel(message: '$error'.replaceFirst('Exception: ', '')),
      ],
      _ => const [HFEmptyPanel(message: 'Loading your availability…')],
    };

    return widget.asTab
        ? TrainerPageBody(onRefresh: _controller.refresh, children: rows)
        : TrainerPage(
            heading: 'Availability',
            onRefresh: _controller.refresh,
            children: rows,
          );
  }

  List<Widget> _rows(AvailabilityMonth data, DateTime month) {
    _seed(data);

    return [
      MonthCalendar(
        month: month,
        data: data,
        onMonth: (step) => ref
            .read(availabilityMonthProvider.notifier)
            .set(DateTime(month.year, month.month + step)),
      ),
      if (data.notice case final notice? when data.isEmpty)
        Padding(
          padding: const EdgeInsets.only(top: 13),
          child: HFEmptyPanel(message: notice),
        ),
      if (data.ranges.isNotEmpty) ...[
        const HFSectionHead(title: 'Saved ranges'),
        SavedRanges(
          ranges: data.ranges,
          canEdit: data.canEdit,
          busy: _busy,
          onDelete: _remove,
        ),
      ],
      if (data.blockedDays.isNotEmpty) ...[
        const HFSectionHead(title: 'Blocked dates'),
        BlockedDaysList(
          days: data.blockedDays,
          canEdit: data.canEdit,
          busy: _busy,
          onUnblock: (day) => _run(() => _controller.unblock(day.id)),
        ),
      ],
      if (!data.canEdit) ...[
        const Padding(
          padding: EdgeInsets.only(top: 13, bottom: 14),
          child: HFEmptyPanel(
            message:
                'Your profile must be approved before you can set '
                'availability.',
          ),
        ),
        if (data.sessionGapMin case final minutes?)
          SessionBreakField(text: '$minutes'),
      ] else
        ...availabilityFormRows(
          draft: _draft,
          errors: _errors,
          savedBreak: data.sessionGapMin,
          busy: _busy,
          status: _status,
          onPickFrom: () => _edit(
            () =>
                pickRangeDate(context, draft: _draft, data: data, isFrom: true),
          ),
          onPickTo: () => _edit(
            () => pickRangeDate(
              context,
              draft: _draft,
              data: data,
              isFrom: false,
            ),
          ),
          onPreset: (preset) =>
              setState(() => _draft = _draft.withPreset(preset)),
          onWeekday: (weekday) =>
              setState(() => _draft = withWeekdayToggled(_draft, weekday)),
          onBreak: (typed) =>
              setState(() => _draft = _draft.copyWith(sessionBreak: typed)),
          onAddSlot: () =>
              setState(() => _draft = withExtraSlot(_draft, data.limits)),
          onRemoveSlot: (index) =>
              setState(() => _draft = withoutSlot(_draft, index)),
          onEditSlot: (index, isStart) => _edit(
            () => pickSlotTime(
              context,
              draft: _draft,
              index: index,
              isStart: isStart,
            ),
          ),
          onSave: () => _save(data),
        ),
    ];
  }
}
