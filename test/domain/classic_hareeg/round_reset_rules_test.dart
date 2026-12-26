import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/round_reset_rules.dart';

/// [pairs] duplicate pairs of spades plus [jokers] jokers and two loose cards.
List<HareegCard> _hand({required int pairs, int jokers = 0}) => [
  for (final rank in CardRank.values.take(pairs))
    for (var deck = 0; deck < 2; deck++)
      HareegCard.standard(rank: rank, suit: CardSuit.spades, deckIndex: deck),
  for (var joker = 0; joker < jokers; joker++)
    HareegCard.joker(deckIndex: 0, jokerIndex: joker),
  HareegCard.standard(
    rank: CardRank.king,
    suit: CardSuit.hearts,
    deckIndex: 0,
  ),
  HareegCard.standard(
    rank: CardRank.king,
    suit: CardSuit.clubs,
    deckIndex: 0,
  ),
];

void main() {
  group('qualifying hand', () {
    bool qualifies({required int pairs, int jokers = 0}) =>
        ClassicHareegRoundResetRules.handQualifies(
          _hand(pairs: pairs, jokers: jokers),
        );

    test('needs four pairs, or three and a joker', () {
      expect(qualifies(pairs: 4), isTrue);
      expect(qualifies(pairs: 5), isTrue);
      expect(qualifies(pairs: 3, jokers: 1), isTrue);
      expect(qualifies(pairs: 3), isFalse);
      expect(qualifies(pairs: 0), isFalse);
    });

    test('jokers do not stand in for a second pair', () {
      expect(qualifies(pairs: 2, jokers: 2), isFalse);
      expect(qualifies(pairs: 2, jokers: 4), isFalse);
    });

    test('same rank in different suits is not a duplicate', () {
      expect(
        ClassicHareegRoundResetRules.duplicatePairCount(_hand(pairs: 0)),
        0,
      );
    });

    test('each copy counts in one pair when more decks are in play', () {
      int pairsOf(int copies) =>
          ClassicHareegRoundResetRules.duplicatePairCount([
            for (var deck = 0; deck < copies; deck++)
              HareegCard.standard(
                rank: CardRank.nine,
                suit: CardSuit.hearts,
                deckIndex: deck,
              ),
          ]);
      expect([for (var n = 0; n <= 5; n++) pairsOf(n)], [0, 0, 1, 1, 2, 2]);
    });
  });

  test('a vote passes on at least half, for every table size', () {
    bool passes(int agrees, int voters) =>
        ClassicHareegRoundResetRules.votePasses([
          for (var i = 0; i < voters; i++) i < agrees,
        ]);
    expect([for (var n = 0; n <= 1; n++) passes(n, 1)], [false, true]);
    expect([for (var n = 0; n <= 2; n++) passes(n, 2)], [false, true, true]);
    expect(
      [for (var n = 0; n <= 3; n++) passes(n, 3)],
      [false, false, true, true],
    );
    expect(passes(0, 0), isFalse);
  });

  group('ballot id', () {
    test('spells out the outcome and every vote in seat order', () {
      final ballot = RoundResetBallot(const {
        PlayerSeat.west: true,
        PlayerSeat.north: false,
        PlayerSeat.east: true,
      });
      expect(
        ballot.actionId,
        'round-reset:passed:east=agree,north=refuse,west=agree',
      );
      final decoded = RoundResetBallot.fromActionId(ballot.actionId)!;
      expect(decoded.votes, ballot.votes);
      expect(decoded.passed, isTrue);
    });

    test('anything malformed or contradictory is refused', () {
      for (final id in [
        'round-reset:',
        'round-reset:passed',
        'round-reset:passed:',
        'round-reset:refused:',
        'round-reset:passed:east=refuse',
        'round-reset:refused:east=agree',
        'round-reset:passed:east=maybe',
        'round-reset:passed:nobody=agree',
        'round-reset:passed:north=agree,east=agree',
        'round-reset:passed:east=agree,east=agree',
        'round-reset:passed:east=agree,',
        'round-reset:passed:extra:east=agree',
      ]) {
        expect(RoundResetBallot.fromActionId(id), isNull, reason: id);
        expect(RoundResetBallot.isRoundResetId(id), isTrue, reason: id);
      }
      expect(RoundResetBallot.fromActionId('draw-stock'), isNull);
      expect(RoundResetBallot.isRoundResetId('draw-stock'), isFalse);
    });
  });
}
