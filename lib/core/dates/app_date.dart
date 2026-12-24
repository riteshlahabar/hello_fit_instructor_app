/// Dates are `dd-mm-yyyy` everywhere (client, 19-11-2026 — hard rule 4).
///
/// That covers both directions: what the trainer reads on a screen and what
/// goes on the wire in a request or comes back in a response. A `DateTime` is
/// still a `DateTime` in memory; only its edges are formatted.
///
/// The parse side accepts ISO as well, because the four client surfaces do not
/// ship together and an endpoint that answered ISO yesterday may still do so.
/// `DateTime.tryParse` alone returns **null** on `18-03-1994`, which is how a
/// trainer's date of birth would silently vanish mid-rollout.
library;

String _pad(int value) => value.toString().padLeft(2, '0');

/// The project timezone is **Asia/Kolkata** (client, 02-12-2026).
///
/// A fixed +05:30, because India has no daylight saving — the same constant
/// the API uses in `common/dates/timezone.ts`.
const Duration _istOffset = Duration(hours: 5, minutes: 30);

/// Moves a **UTC** value onto the IST wall clock and leaves a local one
/// alone.
///
/// The distinction matters and the conversion must not be blanket. A value
/// that came off the wire as ISO is UTC, and printing its UTC fields showed
/// the previous day for anything after 18:30 IST — that is the bug. A value
/// built here from `dd-mm-yyyy` or taken from a date picker is already a
/// local calendar day, and shifting it again would move it.
DateTime _istWallClock(DateTime value) =>
    value.isUtc ? value.add(_istOffset) : value;

/// `18-03-1994`. What a person reads and what the API is sent.
String formatDdMmYyyy(DateTime date) {
  final ist = _istWallClock(date);
  return '${_pad(ist.day)}-${_pad(ist.month)}-'
      '${ist.year.toString().padLeft(4, '0')}';
}

/// `18-03-1994 14:30:05`. The same day, with the clock, in IST.
String formatDdMmYyyyHms(DateTime at) {
  final ist = _istWallClock(at);
  return '${formatDdMmYyyy(at)} '
      '${_pad(ist.hour)}:${_pad(ist.minute)}:${_pad(ist.second)}';
}

/// Reads `24-12-2026 08:30:00` off the API, an IST wall clock, as the instant
/// it names. Null for anything else.
DateTime? parseApiDateTime(Object? value) {
  if (value is! String) return null;

  final match = RegExp(
    r'^(\d{2}-\d{2}-\d{4}) (\d{2}):(\d{2}):(\d{2})$',
  ).firstMatch(value.trim());
  final day = parseApiDate(match?.group(1));
  if (match == null || day == null) return null;

  int part(int group) => int.parse(match.group(group)!);
  return DateTime.utc(
    day.year,
    day.month,
    day.day,
    part(2),
    part(3),
    part(4),
  ).subtract(_istOffset);
}

/// Reads a date off the API: `dd-mm-yyyy` first, ISO as the fallback.
///
/// Null for anything else, including an impossible day — `DateTime(1991, 2, 31)`
/// rolls forward into March rather than failing, so the result is read back.
DateTime? parseApiDate(Object? value) {
  if (value is DateTime) return value;
  if (value is! String) return null;

  final text = value.trim();
  if (text.isEmpty) return null;

  final match = RegExp(r'^(\d{2})-(\d{2})-(\d{4})$').firstMatch(text);
  if (match == null) return DateTime.tryParse(text);

  final day = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final year = int.parse(match.group(3)!);

  final parsed = DateTime(year, month, day);
  final roundTrips =
      parsed.year == year && parsed.month == month && parsed.day == day;

  return roundTrips ? parsed : null;
}
