/// Minute-of-day to the clock a trainer reads: `09:30 AM`.
///
/// Mirrors the API's `common/dates/clock.ts` so a slot that exists only in
/// page 67's unsaved draft prints the same string the saved range comes back
/// as. No `DateTime` is involved: a slot is whole minutes since midnight, so
/// no timezone question arises — rule 4's clock lives on the date beside it.
library;

String _pad(int value) => value.toString().padLeft(2, '0');

/// `570` to `09:30 AM`.
String formatClockMinutes(int minuteOfDay) {
  final minutes = ((minuteOfDay % 1440) + 1440) % 1440;
  final hour24 = minutes ~/ 60;
  final hour12 = hour24 % 12 == 0 ? 12 : hour24 % 12;

  return '${_pad(hour12)}:${_pad(minutes % 60)} '
      '${hour24 < 12 ? 'AM' : 'PM'}';
}

/// `09:00 AM – 12:00 PM`, the pair a slot row shows.
String formatClockRangeMinutes(int startMinute, int endMinute) =>
    '${formatClockMinutes(startMinute)} – ${formatClockMinutes(endMinute)}';
