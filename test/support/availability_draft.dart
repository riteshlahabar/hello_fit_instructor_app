import 'package:trainer_app/features/availability/domain/availability_month.dart';
import 'package:trainer_app/features/availability/domain/range_draft.dart';

/// The policy the API reports on the month read: 05:00–22:00, 15-minute
/// steps, 12 slots, 730 days. Passed into the rules, never held by the draft —
/// it is `app_settings` policy and must not be copied into the app.
const testLimits = RangeLimits(
  openMinute: 5 * 60,
  closeMinute: 22 * 60,
  openTime: '05:00 AM',
  closeTime: '10:00 PM',
  stepMinutes: 15,
  maxSlots: 12,
  maxRangeDays: 730,
  minSessionGapMin: 0,
  maxSessionGapMin: 120,
);

/// 07-12-2026, a Monday — the "today" every page-67 rule is judged against.
final testToday = DateTime(2026, 12, 7);

/// A draft that saves as it stands, unless a test spoils one part of it.
RangeDraft draftOn(
  DateTime from, {
  RangePreset preset = RangePreset.weekly,
  Set<int> weekdays = const {1},
  List<DraftSlot> slots = const [
    DraftSlot(startMinute: 9 * 60, endMinute: 12 * 60),
  ],
}) => const RangeDraft()
    .copyWith(preset: preset, weekdays: weekdays, slots: slots)
    .withFromDate(from);
