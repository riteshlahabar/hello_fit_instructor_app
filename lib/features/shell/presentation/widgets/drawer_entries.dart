import 'package:flutter/material.dart';

import '../shell_controller.dart';

/// One row of the shell drawer: either a shell tab or an existing route.
///
/// **Nothing here is a new screen** (client, 10-12-2026). The drawer is a map
/// of what the app already has — the five tabs, plus page 65's "My account"
/// rows, which until now were reachable only from inside the Profile tab.
class DrawerEntry {
  const DrawerEntry.tab(this.icon, this.label, TrainerTab this.tab)
    : route = null;

  const DrawerEntry.route(this.icon, this.label, String this.route)
    : tab = null;

  final IconData icon;
  final String label;

  /// Set for a tab row: tapping selects it through [ShellController].
  final TrainerTab? tab;

  /// Set for a screen row: tapping pushes it over the shell.
  final String? route;
}

/// The tab rows, in the bottom bar's order and with its icons and labels.
const drawerTabEntries = <DrawerEntry>[
  DrawerEntry.tab(Icons.home_rounded, 'Home', TrainerTab.home),
  DrawerEntry.tab(
    Icons.calendar_month_rounded,
    'Bookings',
    TrainerTab.bookings,
  ),
  DrawerEntry.tab(Icons.people_alt_rounded, 'Clients', TrainerTab.clients),
  DrawerEntry.tab(
    Icons.currency_rupee_rounded,
    'Earnings',
    TrainerTab.earnings,
  ),
  DrawerEntry.tab(
    Icons.event_available_rounded,
    'Availability',
    TrainerTab.availability,
  ),
];

/// Profile (page 65, off the tab bar since 10-12-2026), then its "My
/// account" rows — same titles, icons and routes. Availability is a tab row
/// above, so its page-65 row is not repeated here.
const drawerAccountEntries = <DrawerEntry>[
  DrawerEntry.route(Icons.account_circle_rounded, 'Profile', '/profile'),
  DrawerEntry.route(Icons.person_outline, 'Edit Profile', '/profile/edit'),
  DrawerEntry.route(
    Icons.currency_rupee_rounded,
    'Bank & Payout Details',
    '/profile/bank',
  ),
  DrawerEntry.route(
    Icons.badge_outlined,
    'Certifications & Documents',
    '/profile/documents',
  ),
  DrawerEntry.route(
    Icons.visibility_outlined,
    'Profile Preview',
    '/onboarding/preview',
  ),
  DrawerEntry.route(
    Icons.verified_outlined,
    'Verification Status',
    '/onboarding/status',
  ),
];
