import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// What a count tile is counting, which is what gives it its colour.
///
/// The first three tints are `HFStatusPill`'s own, so a trainer reads the same
/// colour as the same meaning wherever it appears. The rest are for Earnings,
/// whose six tiles each have their own colour (client, 25-12-2026).
enum HFTileTint {
  /// A plain total — grey. Nothing is owed and nothing is finished.
  neutral(HFColors.tileNeutralBg, HFColors.tileNeutralInk),

  /// Confirmed, completed, done — green.
  ok(HFColors.tileOkBg, HFColors.tileOkInk),

  /// Still to happen or still owed an answer — orange.
  warn(HFColors.tileWarnBg, HFColors.tileWarnInk),

  amber(HFColors.tileAmberBg, HFColors.tileAmberInk),
  blue(HFColors.tileBlueBg, HFColors.tileBlueInk),
  violet(HFColors.tileVioletBg, HFColors.tileVioletInk),
  teal(HFColors.tileTealBg, HFColors.tileTealInk);

  const HFTileTint(this.background, this.ink);

  final Color background;
  final Color ink;
}
