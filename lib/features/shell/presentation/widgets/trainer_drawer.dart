import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/tokens.dart';
import '../../../auth/data/auth_providers.dart';
import '../shell_controller.dart';
import 'drawer_entries.dart';
import 'trainer_drawer_header.dart';

/// The shell's navigation drawer (client, 10-12-2026): every menu in one
/// list, opened from the three-line button beside the bell on every tab.
///
/// A tab row switches the shell tab, exactly as the bottom bar does; a screen
/// row pushes its existing route; Log Out is the same `signOut` page 65's
/// button calls, and the router's redirect does the rest.
///
/// Pushed screens carry it too ([popToShell], client, 10-12-2026). There a
/// tab row also returns to `/`, as [ShellNavBar] does, and the highlight
/// marks the screen on show rather than a tab that is hidden behind it.
class TrainerDrawer extends ConsumerWidget {
  const TrainerDrawer({super.key, this.popToShell = false});

  /// True on a pushed screen — see [ShellNavBar.popToShell].
  final bool popToShell;

  static const _logoutInk = Color(0xFFBD3A28);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final current = ref.watch(shellControllerProvider);
    // Null outside a GoRouter (widget tests pump the shell bare).
    final here = GoRouter.maybeOf(
      context,
    )?.routerDelegate.currentConfiguration.matches.lastOrNull?.matchedLocation;

    void open(DrawerEntry entry) {
      Navigator.of(context).pop(); // close the drawer first
      if (entry.tab case final tab?) {
        ref.read(shellControllerProvider.notifier).select(tab);
        if (popToShell) context.go('/');
      } else if (entry.route case final route? when route != here) {
        context.push(route);
      }
    }

    Widget row(DrawerEntry e) => _DrawerRow(
      icon: e.icon,
      label: e.label,
      selected: popToShell
          ? e.route != null && e.route == here
          : e.tab != null && e.tab == current,
      onTap: () => open(e),
    );

    return Drawer(
      backgroundColor: HFColors.ivory,
      // Square, so the orange header meets both edges; no top inset, so it
      // paints under the status bar (user, 10-12-2026).
      shape: const RoundedRectangleBorder(),
      child: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 16),
          children: [
            const TrainerDrawerHeader(),
            const _SectionLabel('MENU'),
            ...drawerTabEntries.map(row),
            const _SectionLabel('MY ACCOUNT'),
            ...drawerAccountEntries.map(row),
            const Divider(color: HFColors.line, indent: 14, endIndent: 14),
            _DrawerRow(
              icon: Icons.logout_rounded,
              label: 'Log Out',
              color: _logoutInk,
              onTap: () {
                Navigator.of(context).pop();
                ref.read(authControllerProvider.notifier).signOut();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// Page 65's group label — small, tracked, orange.
class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 6),
      child: Text(
        text,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w700,
          letterSpacing: 1.7,
          color: HFColors.primary,
        ),
      ),
    );
  }
}

class _DrawerRow extends StatelessWidget {
  const _DrawerRow({
    required this.icon,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.color = HFColors.ink,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? HFColors.primary : color;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 1),
      child: ListTile(
        dense: true,
        selected: selected,
        selectedTileColor: HFColors.soft,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HFRadius.iconButton),
        ),
        leading: Icon(icon, size: 20, color: ink),
        title: Text(
          label,
          style: TextStyle(
            fontSize: 12.5,
            fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            color: ink,
          ),
        ),
        onTap: onTap,
      ),
    );
  }
}
