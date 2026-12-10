import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/features/shell/presentation/trainer_shell.dart';

import 'support/fake_tab_repositories.dart';

/// The shell drawer (client, 10-12-2026): a three-line button on every tab,
/// listing the tabs and page 65's account rows.
void main() {
  Future<void> pumpShell(WidgetTester tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: tabOverrides,
        child: MaterialApp(theme: AppTheme.light(), home: const TrainerShell()),
      ),
    );
    await tester.pumpAndSettle();
  }

  final menu = find.byIcon(Icons.menu_rounded);

  testWidgets('the menu opens the drawer and a tab row switches tab', (
    tester,
  ) async {
    await pumpShell(tester);
    expect(menu, findsOneWidget);

    await tester.tap(menu);
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsOneWidget);
    expect(find.text('Edit Profile'), findsOneWidget);
    expect(find.text('Availability & Locations'), findsNothing);
    await tester.scrollUntilVisible(
      find.text('Log Out'),
      100,
      scrollable: find.descendant(
        of: find.byType(Drawer),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('Log Out'), findsOneWidget);
    await tester.drag(find.byType(Drawer), const Offset(0, 600));
    await tester.pumpAndSettle();

    await tester.tap(
      find.descendant(of: find.byType(Drawer), matching: find.text('Earnings')),
    );
    await tester.pumpAndSettle();
    expect(find.byType(Drawer), findsNothing);
    expect(find.text('EARNINGS'), findsOneWidget);
    expect(menu, findsOneWidget, reason: 'the menu is on every tab');
  });
}
