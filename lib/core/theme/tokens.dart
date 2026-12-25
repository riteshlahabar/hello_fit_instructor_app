import 'package:flutter/material.dart';

/// Design tokens transcribed 1:1 from the client's trainer-app HTML pack
/// (`Trainer app screen/`, page 24 `:root`). Do not invent values here — every
/// colour below appears in that CSS.
abstract final class HFColors {
  // :root vars
  static const ivory = Color(0xFFFFF6EC);
  static const primary = Color(0xFFE33E29);
  static const taupe = Color(0xFFC1B19E);
  static const ink = Color(0xFF161614);
  static const soft = Color(0xFFF3EAE0);
  static const white = Color(0xFFFFF9F2);
  static const muted = Color(0xFF82796F);
  static const line = Color(0xFFEADFD3);

  // Status banner
  static const statusBg = Color(0xFFFFF0E8);
  static const statusBorder = Color(0xFFF4C9B9);
  static const statusTitle = Color(0xFF973C2A);
  static const statusBody = Color(0xFF94685C);
  static const statusTag = Color(0xFFA33D2B);

  // The approved banner reads green (client, 27-11-2026). All four are the
  // pack's own success colours: the pages 33/34 toast (#e4f1e8 / #286443),
  // page 45's success-message border, and the online badge's ink.
  static const okBg = Color(0xFFE4F1E8);
  static const okBorder = Color(0xFFC9E5D0);
  static const okTitle = Color(0xFF286443);
  static const okBody = Color(0xFF58734E);

  // The count tiles above a list read in colour (client, 27-11-2026) — pages
  // 30 and 39. Every pair is one of `HFStatusPill`'s own four tints, so the
  // same colour means the same thing on a tile as on a pill: grey is a plain
  // total, green is confirmed or done, orange is still owed an answer.
  static const tileNeutralBg = Color(0xFFEEE8E1);
  static const tileNeutralInk = Color(0xFF71665C);
  static const tileOkBg = Color(0xFFE9F0E5);
  static const tileOkInk = Color(0xFF58734E);
  static const tileWarnBg = Color(0xFFFFF0E8);
  static const tileWarnInk = Color(0xFFA43D2B);

  // Earnings gives each of its six tiles its own colour (client, 25-12-2026).
  // Backgrounds from the customer app's Explore rows; inks darkened to read.
  static const tileAmberBg = Color(0xFFFBEBCB);
  static const tileAmberInk = Color(0xFF85560C);
  static const tileBlueBg = Color(0xFFE3E8FA);
  static const tileBlueInk = Color(0xFF3B4A9C);
  static const tileVioletBg = Color(0xFFEEE6F8);
  static const tileVioletInk = Color(0xFF65479A);
  static const tileTealBg = Color(0xFFDDF0EF);
  static const tileTealInk = Color(0xFF1F6568);

  // The unfilled part of a progress arc — page 47's `.track` background, the
  // pack's own groove colour. The filled part is always `primary`.
  static const ringTrack = Color(0xFFEEE3D8);

  // Cards
  static const metricCaption = Color(0xFF81766B);
  static const avatarBg = Color(0xFFE8D4C2);
  static const avatarInk = Color(0xFF805640);
  static const navIdle = Color(0xFF887D72);

  static const cardShadow = Color(0x2533251C);
}

/// Corner radii, straight off the CSS.
abstract final class HFRadius {
  static const iconButton = 12.0;
  static const status = 13.0;
  static const metric = 15.0;
  static const card = 16.0;
  static const time = 11.0;
  static const symbol = 8.0;
  static const quick = 13.0;
  static const pill = 20.0;
  static const phone = 34.0;
}

/// Font families. Anton for display, Poppins for UI text — spec 5.9 and the
/// HTML pack both say so.
abstract final class HFFonts {
  static const display = 'Anton';
  static const body = 'Poppins';
}
