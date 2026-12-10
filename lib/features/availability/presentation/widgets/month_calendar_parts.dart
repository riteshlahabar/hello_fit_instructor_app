import 'package:flutter/material.dart';

import '../../../../core/theme/tokens.dart';

const monthNames = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

const weekdayHeads = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];

/// `.monthbar` — the month, a chevron either side.
class MonthBar extends StatelessWidget {
  const MonthBar({super.key, required this.month, required this.onMonth});

  final DateTime month;

  /// -1 and 1.
  final ValueChanged<int> onMonth;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _Chevron(icon: Icons.chevron_left, onTap: () => onMonth(-1)),
        Text(
          '${monthNames[month.month - 1]} ${month.year}',
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
        ),
        _Chevron(icon: Icons.chevron_right, onTap: () => onMonth(1)),
      ],
    );
  }
}

class _Chevron extends StatelessWidget {
  const _Chevron({required this.icon, required this.onTap});

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(9),
      child: Container(
        width: 29,
        height: 29,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: HFColors.soft,
          borderRadius: BorderRadius.circular(9),
        ),
        child: Icon(icon, size: 18, color: HFColors.ink),
      ),
    );
  }
}

/// `.dates button` — the number, the green `.marked` dot under a covered day,
/// the orange ring on today, and a struck-through tint on a blocked date.
class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.day,
    required this.covered,
    required this.blocked,
    required this.isToday,
  });

  final int day;
  final bool covered;
  final bool blocked;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: blocked ? HFColors.statusBg : Colors.transparent,
        borderRadius: BorderRadius.circular(9),
        border: isToday ? Border.all(color: HFColors.primary) : null,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            '$day',
            style: TextStyle(
              fontSize: 10,
              fontWeight: isToday ? FontWeight.w700 : FontWeight.w500,
              color: blocked ? HFColors.statusTag : HFColors.ink,
              decoration: blocked ? TextDecoration.lineThrough : null,
            ),
          ),
          const SizedBox(height: 2),
          Container(
            width: 4,
            height: 4,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: covered && !blocked
                  ? HFColors.okTitle
                  : Colors.transparent,
            ),
          ),
        ],
      ),
    );
  }
}
