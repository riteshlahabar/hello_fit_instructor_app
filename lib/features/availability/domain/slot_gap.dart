import 'availability_month.dart';
import 'range_draft.dart';

// The gap between slots on page 67 (client, 24-12-2026): what may be chosen,
// where `+ Add slot` puts the next row, and which rows are too close. Pure, so
// the screen holds none of it. The API still applies the gap to what customers
// are offered; nothing here changes a saved slot.

const _choices = [0, 15, 30, 45, 60];

/// The gaps the list offers. [saved] is always among them: the API takes any
/// number from 0 to 120, and one that is not in the list must not be lost.
List<int> gapChoices(int saved, RangeLimits limits) => {
  for (final minutes in _choices)
    if (minutes >= limits.minSessionGapMin &&
        minutes <= limits.maxSessionGapMin)
      minutes,
  saved,
}.toList()..sort();

/// Where `+ Add slot` puts the next row, or why it cannot add one.
typedef NextSlot = ({DraftSlot? slot, String? problem});

/// The first row is 09:00–12:00, the design's own sample, clamped into the
/// window the API reports. Each later one takes the last row's length and
/// starts [gap] minutes after it, on the next step the API accepts, past any
/// row already standing there.
NextSlot nextSlot(RangeDraft draft, RangeLimits limits, int gap) {
  final slots = draft.slots;
  if (slots.isEmpty) {
    final start = 9 * 60 < limits.openMinute ? limits.openMinute : 9 * 60;
    final end = 12 * 60 > limits.closeMinute ? limits.closeMinute : 12 * 60;
    return (slot: DraftSlot(startMinute: start, endMinute: end), problem: null);
  }

  // A wrong last row would only be copied into a second wrong one.
  final wrong = draft.errors(limits: limits).slots[slots.length - 1];
  if (wrong != null) {
    return (slot: null, problem: 'Slot ${slots.length}: $wrong');
  }

  final step = limits.stepMinutes;
  int startAfter(DraftSlot slot) =>
      ((slot.endMinute + gap) / step).ceil() * step;

  final length = slots.last.endMinute - slots.last.startMinute;
  var start = startAfter(slots.last);
  for (final slot in _byStart(slots)) {
    if (slot.startMinute < start + length + gap &&
        slot.endMinute + gap > start) {
      start = startAfter(slot);
    }
  }

  if (start + length > limits.closeMinute) {
    return (
      slot: null,
      problem:
          'The next slot would end after closing time (${limits.closeTime})',
    );
  }
  return (
    slot: DraftSlot(startMinute: start, endMinute: start + length),
    problem: null,
  );
}

/// The rows to warn under: the lower row of each pair of neighbours with less
/// than [gap] minutes between them, touching included. An overlap is not here —
/// `range_rules.dart` refuses it.
Set<int> closeSlotRows(List<DraftSlot> slots, int gap) {
  final sorted = slots.indexed.toList()
    ..sort((a, b) => a.$2.startMinute.compareTo(b.$2.startMinute));

  return {
    for (var i = 1; i < sorted.length; i += 1)
      if (sorted[i].$2.startMinute - sorted[i - 1].$2.endMinute case final free
          when free >= 0 && free < gap)
        sorted[i].$1 > sorted[i - 1].$1 ? sorted[i].$1 : sorted[i - 1].$1,
  };
}

List<DraftSlot> _byStart(List<DraftSlot> slots) =>
    [...slots]..sort((a, b) => a.startMinute.compareTo(b.startMinute));
