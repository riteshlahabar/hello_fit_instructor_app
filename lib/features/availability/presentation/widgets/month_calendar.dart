import 'package:flutter/material.dart';

import '../../../../core/dates/app_date.dart';
import '../../../../core/theme/tokens.dart';
import '../../domain/availability_month.dart';
import '../../domain/range_rules.dart';
import 'month_calendar_parts.dart';

/// Page 67's month bar and calendar — `.monthbar` and `.calendar`.
///
/// **The calendar is the read-back, not an input** (the 02-12-2026 shape). A
/// green dot marks every day a saved range covers, the dates the admin has
/// blocked are tinted, and today is ringed; the hours themselves are set by
/// the From/To form below it. So a cell has nothing to do when tapped and is
/// not tappable — the design's selected-date line went with it.
///
/// The covered days are the API's answer, not a local recomputation: "is this
/// day covered" is the same rule `findSlots` applies to the customer's grid,
/// and a second implementation here would be a second chance to disagree with
/// it.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.data,
    required this.onMonth,
  });

  /// The first day of the month on show.
  final DateTime month;
  final AvailabilityMonth data;

  /// -1 and 1 — the two chevrons of the month bar.
  final ValueChanged<int> onMonth;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        MonthBar(month: month, onMonth: onMonth),
        const SizedBox(height: 9),
        Container(
          padding: const EdgeInsets.all(11),
          decoration: BoxDecoration(
            color: HFColors.white,
            border: Border.all(color: HFColors.line),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Column(
            children: [
              Row(
                children: [
                  for (final head in weekdayHeads)
                    Expanded(
                      child: Center(
                        child: Text(
                          head,
                          style: const TextStyle(
                            fontSize: 8,
                            fontWeight: FontWeight.w600,
                            color: HFColors.muted,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              ..._weeks(),
            ],
          ),
        ),
      ],
    );
  }

  /// The month as rows of seven, Sunday first, blanks before day 1.
  List<Widget> _weeks() {
    final lead = apiWeekday(month);
    final dayCount = DateTime(month.year, month.month + 1, 0).day;
    final cells = <Widget>[
      for (var i = 0; i < lead; i += 1) const Expanded(child: SizedBox()),
      for (var day = 1; day <= dayCount; day += 1) Expanded(child: _cell(day)),
    ];
    while (cells.length % 7 != 0) {
      cells.add(const Expanded(child: SizedBox()));
    }

    return [
      for (var i = 0; i < cells.length; i += 7)
        Padding(
          padding: const EdgeInsets.only(bottom: 3),
          child: Row(children: cells.sublist(i, i + 7)),
        ),
    ];
  }

  Widget _cell(int day) {
    final key = formatDdMmYyyy(DateTime(month.year, month.month, day));

    return DayCell(
      day: day,
      covered: data.coveredDays.contains(key),
      blocked: data.blockedDays.any(
        (entry) => entry.date != null && formatDdMmYyyy(entry.date!) == key,
      ),
      isToday: data.today != null && formatDdMmYyyy(data.today!) == key,
    );
  }
}
