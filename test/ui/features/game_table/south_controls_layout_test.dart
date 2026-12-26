import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_table_play_planner.dart'
    show ClassicHareegMeldSuggestion;
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/opening_rules.dart';
import 'package:hareeg_table/ui/core/cards/card_theme_registry.dart';
import 'package:hareeg_table/ui/core/cards/card_view.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/physical_table_playfield.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/south_meld_controls.dart';
import 'package:material_ui/material_ui.dart';

HareegCard _card(CardRank rank, CardSuit suit, int deck) =>
    HareegCard.standard(rank: rank, suit: suit, deckIndex: deck);

void main() {
  testWidgets('Undo leaves the meld button where it was', (tester) async {
    Future<void> pump({required bool canUndo}) => tester.pumpWidget(
      MaterialApp(
        home: Stack(
          children: [
            Positioned(
              right: 20,
              bottom: 20,
              width: 72,
              child: SouthSideControls(
                meldRequirement: 51,
                meldSelectionValue: 51,
                meldSelectionValid: true,
                meldSelectionHasOpened: false,
                onPlaySelectedMeld: () {},
                compact: false,
                canReturnOpeningMelds: canUndo,
                onReturnOpeningMelds: () {},
              ),
            ),
          ],
        ),
      ),
    );

    await pump(canUndo: false);
    final before = tester.getRect(find.text('51'));
    await pump(canUndo: true);

    expect(tester.getRect(find.text('51')), before);
    expect(
      tester.getRect(find.byIcon(Icons.undo_rounded)).bottom,
      lessThan(before.top),
    );
  });

  for (final size in const [Size(844, 390), Size(740, 360), Size(930, 430)]) {
    testWidgets('suggestions cover neither my melds nor the discard at '
        '${size.width.toInt()}x${size.height.toInt()}', (tester) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final discard = _card(CardRank.nine, CardSuit.clubs, 0);
      final laid = [
        for (final rank in [CardRank.four, CardRank.five, CardRank.six])
          _card(rank, CardSuit.hearts, 0),
      ];
      final offered = [
        for (final suit in [CardSuit.clubs, CardSuit.spades, CardSuit.hearts])
          _card(CardRank.king, suit, 0),
      ];
      await tester.pumpWidget(
        MaterialApp(
          home: PhysicalTablePlayfield(
            theme: CardThemeRegistry.byId(null),
            centerStock: true,
            stockCount: 30,
            discardPile: [discard],
            topDiscard: discard,
            pendingDiscard: null,
            cardCounts: const {},
            tableMelds: {
              PlayerSeat.south: [
                PlacedMeld.fromCards(laid),
                PlacedMeld.fromCards(laid),
              ],
            },
            southCards: offered,
            selectedIds: const {},
            onCardTap: (_) {},
            onCardLongPress: (_) {},
            onReorderHand: (_, _) {},
            canDiscardCard: (_) => false,
            canPlayCardOnTable: (_) => false,
            canPlaceMeldOnTable: (_) => false,
            canPlayCardOnMeld: (_, _) => false,
            canRetractMeld: (_, _) => false,
            onDiscardCard: (_) {},
            onPlayCardOnTable: (_) {},
            onPlayCardOnMeld: (_, _) {},
            onRetractMeld: (_, _) {},
            canDrawStock: false,
            canTakeDiscard: false,
            canReturnDiscard: false,
            canClaimFifty: false,
            canReturnOpeningMelds: false,
            onDrawStock: () {},
            onTakeDiscard: () {},
            onReturnDiscard: () {},
            onClaimFifty: () {},
            onReturnOpeningMelds: () {},
            fiftySecondsRemaining: null,
            fiftyTotalSeconds: 5,
            fiftyPulse: false,
            meldRequirement: 51,
            meldSelectionValue: 30,
            meldSelectionValid: true,
            meldSelectionHasOpened: true,
            onPlaySelectedMeld: () {},
            meldSuggestions: [
              ClassicHareegMeldSuggestion(actionId: 'kings', cards: offered),
            ],
            showMeldSuggestions: true,
            onMeldSuggestion: (_) {},
            isHumanTurn: true,
            isCpuRunning: false,
            currentSeat: PlayerSeat.south,
            activeSeats: PlayerSeat.values.toSet(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final rack = tester.getRect(find.byType(AnimatedSwitcher).last);
      final others = find.byWidgetPredicate(
        (widget) =>
            widget is HareegCardView &&
            (widget.card == discard || laid.contains(widget.card)),
      );
      expect(others, findsNWidgets(7));
      for (final element in others.evaluate()) {
        final rect = tester.getRect(find.byWidget(element.widget));
        expect(rack.overlaps(rect), isFalse, reason: '$rack over $rect');
      }
    });
  }
}
