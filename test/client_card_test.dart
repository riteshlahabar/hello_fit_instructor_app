import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:trainer_app/core/theme/app_theme.dart';
import 'package:trainer_app/core/theme/tokens.dart';
import 'package:trainer_app/core/widgets/hf_list_pieces.dart';
import 'package:trainer_app/features/clients/domain/client_models.dart';
import 'package:trainer_app/features/clients/presentation/widgets/client_card.dart';

/// Page 38's client card and the colour the count tiles read in.
///
/// The card was already built and already pushed page 39 — the client asked
/// on 27-11-2026 for a card per client that opens the profile, so this suite
/// is the proof it does, rather than a claim that it does.
void main() {
  const aditi = TrainerClient(
    id: 'cus-1',
    name: 'Aditi K.',
    initials: 'AK',
    service: 'Personal Training',
    sessions: 6,
    completed: 4,
    upcoming: 2,
    value: 5400,
    joinedAt: '12-08-2026',
    firstSessionOn: '14-08-2026',
    lastSessionOn: '20-11-2026',
    active: true,
  );

  const rahul = TrainerClient(
    id: 'cus-2',
    name: 'Rahul M.',
    initials: 'RM',
    service: 'Yoga',
    sessions: 1,
    completed: 1,
    upcoming: 0,
    value: 900,
    joinedAt: '02-09-2026',
    firstSessionOn: '05-09-2026',
    lastSessionOn: '05-09-2026',
    active: false,
  );

  Future<List<String>> pumpCards(WidgetTester tester) async {
    final opened = <String>[];

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Column(
            children: [
              for (final client in [aditi, rahul])
                ClientCard(client: client, onTap: () => opened.add(client.id)),
            ],
          ),
        ),
      ),
    );

    return opened;
  }

  group('page 38 client cards', () {
    testWidgets('every client gets a card of their own', (tester) async {
      await pumpCards(tester);

      expect(find.byType(ClientCard), findsNWidgets(2));
      expect(find.text('Aditi K.'), findsOneWidget);
      expect(find.text('Rahul M.'), findsOneWidget);
    });

    testWidgets('tapping a card opens that client, not the first', (
      tester,
    ) async {
      final opened = await pumpCards(tester);

      await tester.tap(find.text('Rahul M.'));
      await tester.pump();

      expect(opened, ['cus-2']);
    });

    testWidgets('the card shows it leads somewhere', (tester) async {
      await pumpCards(tester);

      // The affordance the pack draws and the conversion had: without it the
      // card is tappable and does not look it, which is what the client was
      // reporting.
      expect(find.byIcon(Icons.chevron_right_rounded), findsNWidgets(2));
    });

    testWidgets('an inactive client is dated by their last session', (
      tester,
    ) async {
      await pumpCards(tester);

      expect(find.text('Yoga · Last session 05-09-2026'), findsOneWidget);
      expect(
        find.text('Personal Training · Joined 12-08-2026'),
        findsOneWidget,
      );
    });
  });

  group('count tiles in colour (client, 27-11-2026)', () {
    Future<void> pumpTiles(WidgetTester tester, List<HFTileTint> tints) =>
        tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: HFCountTiles(
                tiles: const [
                  ('6', 'Sessions'),
                  ('4', 'Completed'),
                  ('2', 'Upcoming'),
                ],
                tints: tints,
              ),
            ),
          ),
        );

    Iterable<Color?> fillsOf(WidgetTester tester) => tester
        .widgetList<Container>(find.byType(Container))
        .map((c) => (c.decoration as BoxDecoration?)?.color);

    testWidgets('pages 30 and 39 read grey, green, orange', (tester) async {
      await pumpTiles(tester, const [
        HFTileTint.neutral,
        HFTileTint.ok,
        HFTileTint.warn,
      ]);

      final fills = fillsOf(tester).toList();
      expect(fills, contains(HFColors.tileNeutralBg));
      expect(fills, contains(HFColors.tileOkBg));
      expect(fills, contains(HFColors.tileWarnBg));
    });

    testWidgets('no tint leaves Dashboard and Earnings as they were', (
      tester,
    ) async {
      await pumpTiles(tester, const []);

      final fills = fillsOf(tester).toList();
      expect(fills.where((c) => c == HFColors.soft), hasLength(3));
      expect(fills, isNot(contains(HFColors.tileOkBg)));
    });
  });
}
