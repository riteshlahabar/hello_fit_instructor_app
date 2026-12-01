/// The one email check in the app, so page 12 and page 66 agree.
///
/// Deliberately loose: `something@something.tld` with no spaces. The server's
/// `@IsEmail()` is the real rule and a unique index is the real conflict, so a
/// stricter pattern here could only ever refuse an address the API would have
/// accepted. What it does catch is the typo worth catching on the handset — a
/// missing `@`, a trailing comma, a name typed into the wrong box — rather
/// than letting the applicant press Save and wait for a 400.
bool isEmailish(String value) {
  final trimmed = value.trim();
  if (trimmed.isEmpty) return false;

  return RegExp(r'^[^@\s,]+@[^@\s,]+\.[^@\s,.]{2,}$').hasMatch(trimmed);
}
