import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/opening_rules.dart';
import 'package:hareeg_table/ui/core/cards/card_theme_registry.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/physical_table_playfield.dart';

/// Dropping a hand card anywhere over a table meld must reach that meld.
///
/// Sweeps a grid of points inside every meld on a phone-sized table, with a
/// full table (every lane populated, controls showing), and drags a hand
/// card so the finger releases on each point. Overlapping layers (the south
/// lane, the hand band, the meld controls) used to swallow drops over the
/// lower parts of the side lanes and the ends of the north lane.
void main() {
  for (final size in const [Size(740, 340), Size(844, 390), Size(915, 412)]) {
    testWidgets('every point of every meld takes a cover at $size', (
      tester,
    ) async {
      tester.view.physicalSize = size;
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);

      final drops = <TableMeldDropTarget>[];
      await _pumpFullTable(tester, size: size, onDrop: drops.add);

      final misses = <String>[];
      var probes = 0;
      for (final seat in PlayerSeat.values) {
        for (var index = 0; index < _meldsPerSeat; index++) {
          final meldFinder = find.byKey(
            ValueKey('table-meld-${seat.name}-$index-normal'),
          );
          if (meldFinder.evaluate().isEmpty) continue;
          final rect = tester.getRect(meldFinder);
          for (final fx in const [0.15, 0.5, 0.85]) {
            for (final fy in const [0.2, 0.5, 0.8]) {
              final point = Offset(
                rect.left + rect.width * fx,
                rect.top + rect.height * fy,
              );
              probes += 1;
              drops.clear();
              await _dragHandCardTo(tester, point);
              final hit =
                  drops.isNotEmpty &&
                  drops.single.owner == seat &&
                  drops.single.meldIndex == index;
              if (!hit) {
                misses.add(
                  '${seat.name}#$index @ ${point.dx.toStringAsFixed(0)},'
                  '${point.dy.toStringAsFixed(0)} -> '
                  '${drops.isEmpty ? 'nothing' : '${drops.single.owner.name}#${drops.single.meldIndex}'}',
                );
              }
            }
          }
        }
      }
      expect(
        misses,
        isEmpty,
        reason: '${misses.length}/$probes drops missed:\n${misses.join('\n')}',
      );
    });
  }
}

const _meldsPerSeat = 4;

Future<void> _dragHandCardTo(WidgetTester tester, Offset point) async {
  final handCard = find.byKey(const ValueKey('south-hand-drag-deck-99-two-spades'));
  final start = tester.getCenter(handCard);
  final gesture = await tester.startGesture(start);
  await tester.pump(const Duration(milliseconds: 20));
  // Move in steps so the drag passes through intermediate targets the way a
  // finger does.
  const steps = 6;
  for (var i = 1; i <= steps; i++) {
    await gesture.moveTo(Offset.lerp(start, point, i / steps)!);
    await tester.pump(const Duration(milliseconds: 16));
  }
  await gesture.up();
  await tester.pumpAndSettle();
}

Future<void> _pumpFullTable(
  WidgetTester tester, {
  required Size size,
  required void Function(TableMeldDropTarget target) onDrop,
}) async {
  PlacedMeld run(CardSuit suit, int deck) => PlacedMeld.fromCards([
    HareegCard.standard(rank: CardRank.four, suit: suit, deckIndex: deck),
    HareegCard.standard(rank: CardRank.five, suit: suit, deckIndex: deck),
    HareegCard.standard(rank: CardRank.six, suit: suit, deckIndex: deck),
    HareegCard.standard(rank: CardRank.seven, suit: suit, deckIndex: deck),
  ]);
  final melds = {
    for (final seat in PlayerSeat.values)
      seat: [
        for (var i = 0; i < _meldsPerSeat; i++)
          run(
            CardSuit.values[i % CardSuit.values.length],
            10 + seat.index * 10 + i,
          ),
      ],
  };
  final hand = [
    for (final rank in const [
      CardRank.two,
      CardRank.three,
      CardRank.eight,
      CardRank.nine,
      CardRank.ten,
      CardRank.jack,
      CardRank.queen,
    ])
      HareegCard.standard(rank: rank, suit: CardSuit.spades, deckIndex: 99),
  ];
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: SizedBox(
          width: size.width,
          height: size.height,
          child: PhysicalTablePlayfield(
            theme: CardThemeRegistry.byId(null),
            stockCount: 30,
            discardPile: const [],
            topDiscard: null,
            pendingDiscard: null,
            cardCounts: const {
              PlayerSeat.south: 7,
              PlayerSeat.east: 9,
              PlayerSeat.north: 9,
              PlayerSeat.west: 9,
            },
            tableMelds: melds,
            southCards: hand,
            selectedIds: const {},
            onCardTap: (_) {},
            onCardLongPress: (_) {},
            onReorderHand: (_, _) {},
            canDiscardCard: (_) => false,
            canPlayCardOnTable: (_) => false,
            canPlaceMeldOnTable: (_) => false,
            canPlayCardOnMeld: (_, _) => true,
            canRetractMeld: (_, _) => false,
            onDiscardCard: (_) {},
            onPlayCardOnTable: (_) {},
            onPlayCardOnMeld: (_, target) => onDrop(target),
            onRetractMeld: (_, _) {},
            canDrawStock: false,
            canTakeDiscard: false,
            canReturnDiscard: false,
            canClaimFifty: false,
            canReturnOpeningMelds: true,
            onDrawStock: () {},
            onTakeDiscard: () {},
            onReturnDiscard: () {},
            onClaimFifty: () {},
            onReturnOpeningMelds: () {},
            fiftySecondsRemaining: null,
            fiftyTotalSeconds: 50,
            fiftyPulse: false,
            meldRequirement: 51,
            meldSelectionValue: null,
            meldSelectionValid: false,
            meldSelectionHasOpened: true,
            onPlaySelectedMeld: null,
            meldSuggestions: const [],
            showMeldSuggestions: false,
            onMeldSuggestion: (_) {},
            isHumanTurn: true,
            isCpuRunning: false,
            currentSeat: PlayerSeat.south,
            activeSeats: PlayerSeat.values.toSet(),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}
