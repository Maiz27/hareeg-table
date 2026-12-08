import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_move_plan.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_observation.dart';
import 'package:hareeg_table/cpu/classic_hareeg/expert_cpu_move_planner.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_action.dart';
import 'package:hareeg_table/cpu/classic_hareeg/fifty_hold_bet.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/opening_rules.dart';

void main() {
  group('CpuTemperament.forSeat', () {
    test('a match seed always gives the same seat temperaments', () {
      // Pinned, so a hash that varied between runs or platforms (a salted
      // `hashCode`, say) would fail here instead of breaking replays.
      const c = CpuTemperament.cautious;
      const b = CpuTemperament.balanced;
      const d = CpuTemperament.daring;
      const expected = {
        1: [b, b, c, c],
        7: [b, d, b, b],
        42: [c, d, c, b],
        123456: [d, c, d, d],
      };
      expect(PlayerSeat.values, [
        PlayerSeat.south,
        PlayerSeat.east,
        PlayerSeat.north,
        PlayerSeat.west,
      ]);
      for (final MapEntry(key: seed, value: temperaments) in expected.entries) {
        expect(
          [
            for (final seat in PlayerSeat.values)
              CpuTemperament.forSeat(matchSeed: seed, seat: seat),
          ],
          temperaments,
          reason: 'seed $seed',
        );
      }
    });

    test('an unknown match seed plays every seat balanced', () {
      for (final seat in PlayerSeat.values) {
        expect(
          CpuTemperament.forSeat(matchSeed: null, seat: seat),
          CpuTemperament.balanced,
        );
      }
    });

    test('every temperament turns up across matches', () {
      final seen = {
        for (var seed = 0; seed < 200; seed += 1)
          for (final seat in PlayerSeat.values)
            CpuTemperament.forSeat(matchSeed: seed, seat: seat),
      };
      expect(seen, CpuTemperament.values.toSet());
    });
  });

  group('FiftyHoldBet', () {
    // East holds a run of four and junk: it can go out now (meld the run,
    // throw the 2♠), or keep the run and throw the 2♠ to wait for a 6♦ or J♦
    // from South, the seat before it.
    final run = [
      _card(CardRank.seven, CardSuit.diamonds),
      _card(CardRank.eight, CardSuit.diamonds),
      _card(CardRank.nine, CardSuit.diamonds),
      _card(CardRank.ten, CardSuit.diamonds),
    ];
    final junk = _card(CardRank.two, CardSuit.spades);

    EndgameKeepOption decide({
      required CpuTemperament temperament,
      int opponentCards = 8,
      int ownScore = 10,
      int targetScore = 0,
      int stockCount = 30,
      int roundNumber = 2,
      List<HareegCard>? hand,
      Map<PlayerSeat, List<PlacedMeld>> tableMelds = const {},
      List<HareegCard> discardPile = const [],
    }) {
      final ownHand = hand ?? [...run, junk];
      final observation = _observation(
        discardPile: discardPile,
        ownHand: ownHand,
        temperament: temperament,
        opponentCards: opponentCards,
        ownScore: ownScore,
        targetScore: targetScore,
        stockCount: stockCount,
        roundNumber: roundNumber,
        tableMelds: tableMelds,
      );
      return FiftyHoldBet.choose(
        observation,
        discardPreference: [
          for (final card in ownHand.reversed)
            if (!card.isJoker) card.id,
        ],
      )!;
    }

    test('South is the seat whose discard a Fifty would take', () {
      expect(_observation(ownHand: [...run, junk]).opponents.last, _target);
    });

    test('a daring seat takes a close bet the others pass up', () {
      final daring = decide(temperament: CpuTemperament.daring);
      expect(daring.finishes, isFalse);
      expect(daring.holdsForFifty, isTrue);
      expect(daring.discard.id, junk.id);
      expect(daring.kept.map((card) => card.id), run.map((card) => card.id));

      expect(decide(temperament: CpuTemperament.balanced).finishes, isTrue);
      expect(decide(temperament: CpuTemperament.cautious).finishes, isTrue);
    });

    test('everyone holds when the +3 is what knocks out the seat before', () {
      // South sits at 20 with eight cards: caught by a normal finish it lands
      // on 28, but a Fifty's +3 more puts it on 31 and out of the match.
      for (final temperament in CpuTemperament.values) {
        final option = decide(temperament: temperament, targetScore: 20);
        expect(option.holdsForFifty, isTrue, reason: temperament.name);
      }
    });

    test('a cautious seat never holds when being caught eliminates it', () {
      // At 27, caught with the four kept cards is 31: out of the match.
      final cautious = decide(
        temperament: CpuTemperament.cautious,
        ownScore: 27,
        targetScore: 20,
      );
      expect(cautious.finishes, isTrue);
      final daring = decide(
        temperament: CpuTemperament.daring,
        ownScore: 27,
        targetScore: 20,
        opponentCards: 14,
      );
      expect(daring.odds.eliminatedIfCaught, isTrue);
      expect(daring.holdsForFifty, isTrue);
    });

    test('a cautious seat that cannot go out still keeps out of elimination '
        'when it can', () {
      // Review finding: the veto only applied when a finish existed. At 28,
      // keeping 4♥ 5♥ 6♥ K♠ would put the seat on 32 if caught; laying the
      // run first keeps one card.
      final hand = [
        _card(CardRank.four, CardSuit.hearts),
        _card(CardRank.five, CardSuit.hearts),
        _card(CardRank.six, CardSuit.hearts),
        _card(CardRank.king, CardSuit.spades),
        _card(CardRank.two, CardSuit.clubs),
      ];
      List<EndgameKeepOption> options(CpuTemperament temperament) =>
          FiftyHoldBet.optionsFor(
            _observation(ownHand: hand, temperament: temperament, ownScore: 28),
            discardPreference: [for (final card in hand.reversed) card.id],
          );
      final cautious = options(CpuTemperament.cautious);
      expect(cautious.where((option) => option.finishes), isEmpty);
      expect(cautious, isNotEmpty);
      expect(
        cautious.where((option) => option.odds.eliminatedIfCaught),
        isEmpty,
      );
      expect(
        options(
          CpuTemperament.daring,
        ).where((option) => option.odds.eliminatedIfCaught),
        isNotEmpty,
      );
    });

    test('nobody holds when another seat is one or two cards from out', () {
      for (final temperament in CpuTemperament.values) {
        for (final cards in [1, 2]) {
          expect(
            decide(temperament: temperament, opponentCards: cards).finishes,
            isTrue,
            reason: '${temperament.name}, opponents on $cards',
          );
        }
      }
    });

    test('nobody holds when the stock runs out before the next turn', () {
      for (final temperament in CpuTemperament.values) {
        expect(
          decide(temperament: temperament, stockCount: 3).finishes,
          isTrue,
          reason: temperament.name,
        );
      }
    });

    test('nobody holds in the first dealt round, where a Fifty pays −1', () {
      expect(
        decide(temperament: CpuTemperament.daring, roundNumber: 1).finishes,
        isTrue,
      );
    });

    test('never holds where no Fifty can be made', () {
      // Three fours and a king: only another four thrown by the seat before
      // could complete a Fifty (a 4♦, or the twin of a four the seat throws
      // itself), and every other four is already in the discard pile.
      final hand = [
        _card(CardRank.king, CardSuit.spades),
        _card(CardRank.four, CardSuit.hearts),
        _card(CardRank.four, CardSuit.clubs),
        _card(CardRank.four, CardSuit.spades),
      ];
      final deadFours = [
        _card(CardRank.four, CardSuit.diamonds),
        _card(CardRank.four, CardSuit.diamonds, 1),
        _card(CardRank.four, CardSuit.hearts, 1),
        _card(CardRank.four, CardSuit.clubs, 1),
        _card(CardRank.four, CardSuit.spades, 1),
      ];
      final keeps = FiftyHoldBet.optionsFor(
        _observation(
          ownHand: hand,
          temperament: CpuTemperament.daring,
          discardPile: deadFours,
        ),
        discardPreference: [for (final card in hand.reversed) card.id],
      ).where((option) => !option.finishes);
      expect(keeps, isNotEmpty);
      for (final option in keeps) {
        expect(
          option.odds.fiftyOuts,
          0,
          reason: option.kept.map((card) => card.label).join(' '),
        );
      }
      final option = decide(
        temperament: CpuTemperament.daring,
        hand: hand,
        discardPile: deadFours,
      );
      expect(option.finishes, isTrue);
    });

    group('judges a hold against the table its plays leave', () {
      // Review findings: options that lay cards this turn were judged against
      // the table before the turn.
      final westRun = PlacedMeld.fromCards([
        _card(CardRank.six, CardSuit.clubs, 1),
        _card(CardRank.seven, CardSuit.clubs, 1),
        _card(CardRank.eight, CardSuit.clubs, 1),
      ]);
      final nineClubs = _card(CardRank.nine, CardSuit.clubs);
      final tenClubs = _card(CardRank.ten, CardSuit.clubs);
      final hearts = [
        _card(CardRank.four, CardSuit.hearts),
        _card(CardRank.five, CardSuit.hearts),
        _card(CardRank.six, CardSuit.hearts),
      ];

      List<EndgameKeepOption> options(
        List<HareegCard> hand, {
        Map<PlayerSeat, List<PlacedMeld>>? tableMelds,
        int stockCount = 30,
      }) {
        return FiftyHoldBet.optionsFor(
          _observation(
            ownHand: hand,
            temperament: CpuTemperament.daring,
            tableMelds:
                tableMelds ??
                {
                  PlayerSeat.west: [westRun],
                },
            stockCount: stockCount,
          ),
          // The first card is the one the seat would most like to throw.
          discardPreference: [for (final card in hand) card.id],
        );
      }

      test('never throws a card its own play turned into a cover', () {
        // Laying 9♣ on 6-7-8♣ makes the 10♣ a cover, which cannot be thrown.
        final all = options([tenClubs, nineClubs, ...hearts]);
        expect(
          all.where(
            (option) =>
                !option.finishes &&
                option.played.any((card) => card.id == nineClubs.id) &&
                option.discard.id == tenClubs.id,
          ),
          isEmpty,
        );
      });

      test('says which meld each planned cover goes on', () {
        final laysNine = options([nineClubs, ...hearts, tenClubs]).where(
          (option) =>
              option.played.length == 1 &&
              option.played.single.id == nineClubs.id,
        );
        expect(laysNine, isNotEmpty);
        for (final option in laysNine) {
          expect(option.covers, hasLength(1));
          expect(option.covers.single.targetSeat, PlayerSeat.west);
          expect(option.covers.single.meldIndex, 0);
        }
      });

      test('never throws a card a table joker stands in for', () {
        // The engine refuses that discard: the card must replace the joker.
        final standIn = HareegCard.joker(
          deckIndex: 0,
          jokerIndex: 0,
          representedIdentity: const CardIdentity(
            rank: CardRank.king,
            suit: CardSuit.spades,
          ),
        );
        final kingSpades = _card(CardRank.king, CardSuit.spades);
        final all = options(
          [kingSpades, ...hearts, _card(CardRank.two, CardSuit.clubs)],
          tableMelds: {
            PlayerSeat.west: [
              PlacedMeld.fromCards([
                _card(CardRank.jack, CardSuit.spades, 1),
                _card(CardRank.queen, CardSuit.spades, 1),
                standIn,
              ]),
            ],
          },
        );
        expect(
          all.where(
            (option) => !option.finishes && option.discard.id == kingSpades.id,
          ),
          isEmpty,
        );
      });

      test('a joker still in the stock is a draw out, never a Fifty out', () {
        final hand = [...hearts, _card(CardRank.two, CardSuit.clubs)];
        EndgameKeepOption hold(int jokerCount) => FiftyHoldBet.optionsFor(
          _observation(
            ownHand: hand,
            temperament: CpuTemperament.daring,
            jokerCount: jokerCount,
          ),
          discardPreference: [for (final card in hand.reversed) card.id],
        ).firstWhere((option) => option.kept.length == 3);
        final without = hold(0).odds;
        final withJokers = hold(3).odds;
        expect(withJokers.normalOuts, without.normalOuts + 3);
        expect(withJokers.fiftyOuts, without.fiftyOuts);
      });

      test('a Fifty can still come on the last discard before the stock '
          'runs out', () {
        // Three opponents and three cards left: each draws once, so South
        // still throws, but the seat itself will not get to draw.
        final hold = options(
          [...hearts, _card(CardRank.two, CardSuit.clubs)],
          tableMelds: const {},
          stockCount: 3,
        ).firstWhere((option) => option.kept.length == 3);
        expect(hold.odds.fiftyChance, greaterThan(0));
        expect(hold.odds.normalFinishChance, 0);
      });
    });

    test('lays the planned meld, not another grouping of its cards', () {
      // Review finding: three sevens, 8♣ 9♣ for West's 10-J-Q♣ and a 2♦. A
      // 7♣ 8♣ 9♣ run uses only planned cards, but strands 7♥ 7♠ and leaves
      // nothing to go on the run.
      final sevens = [
        _card(CardRank.seven, CardSuit.clubs),
        _card(CardRank.seven, CardSuit.hearts),
        _card(CardRank.seven, CardSuit.spades),
      ];
      final eightClubs = _card(CardRank.eight, CardSuit.clubs);
      final nineClubs = _card(CardRank.nine, CardSuit.clubs);
      final twoDiamonds = _card(CardRank.two, CardSuit.diamonds);
      final hand = [...sevens, eightClubs, nineClubs, twoDiamonds];
      final westRun = PlacedMeld.fromCards([
        _card(CardRank.ten, CardSuit.clubs, 1),
        _card(CardRank.jack, CardSuit.clubs, 1),
        _card(CardRank.queen, CardSuit.clubs, 1),
      ]);
      final strayRun = ClassicHareegActionIds.playMeldActionId([
        sevens.first.id,
        eightClubs.id,
        nineClubs.id,
      ]);
      final base = _observation(
        ownHand: hand,
        tableMelds: {
          PlayerSeat.west: [westRun],
        },
      );
      // With and without the tier's own ranking offering the stray run, so
      // both the ranked meld and the offered melds are checked.
      final strayPartition = MeldPartition(
        melds: [
          PlacedMeld.fromCards([sevens.first, eightClubs, nineClubs]),
        ],
        cardsUsed: [sevens.first, eightClubs, nineClubs],
        cardsRemaining: [sevens[1], sevens[2], twoDiamonds],
        jokerAssignments: const [],
      );
      for (final partitions in <MeldPartitionView>[
        const EmptyMeldPartitionView(),
        _FixedPartitions([strayPartition]),
      ]) {
        final observation = CpuObservationFacts(
          partitions: partitions,
          seat: base.seat,
          ownHand: hand,
          handCounts: {
            for (final seat in base.opponents) seat: base.handCountFor(seat),
          },
          tableMelds: base.tableMelds,
          stockCount: base.stockCount,
          roundNumber: base.roundNumber,
          openingState: base.openingState,
          ownScore: base.ownScore,
          temperament: base.temperament,
          legalActionIds: [
            strayRun,
            ClassicHareegActionIds.playMeldActionId([
              for (final card in sevens) card.id,
            ]),
            ClassicHareegActionIds.placeCoverActionId(
              targetSeat: PlayerSeat.west,
              meldIndex: 0,
              cardIds: [nineClubs.id],
            ),
            for (final card in hand)
              '${ClassicHareegActionIds.discardPrefix}${card.id}',
          ],
        );
        final plan = const ExpertCpuMovePlanner().plan(observation);
        final which = partitions.runtimeType.toString();
        expect(plan.scenario, isNot(ClassicHareegCpuMoveScenario.drawStock));
        expect(plan.actionId, isNot(strayRun), reason: which);
        final laid = ClassicHareegActionIds.describe(plan.actionId!).cardIds;
        expect(
          laid.toSet().containsAll({sevens[1].id, sevens[2].id}) ||
              laid.single == nineClubs.id,
          isTrue,
          reason: '$which: ${plan.actionId}',
        );
      }
    });

    group('a drawn second cover breaks a three-card hold', () {
      // Holding 4♥ 5♥ (building a run) and 9♣ (a cover on West's 6-7-8♣,
      // kept as a chain starter), East draws 5♣: another cover. Covers cannot
      // be discarded, so waiting on means breaking the run.
      final westRun = PlacedMeld.fromCards([
        _card(CardRank.six, CardSuit.clubs, 1),
        _card(CardRank.seven, CardSuit.clubs, 1),
        _card(CardRank.eight, CardSuit.clubs, 1),
      ]);
      final fourHearts = _card(CardRank.four, CardSuit.hearts);
      final fiveHearts = _card(CardRank.five, CardSuit.hearts);
      final nineClubs = _card(CardRank.nine, CardSuit.clubs);
      final fiveClubs = _card(CardRank.five, CardSuit.clubs);
      final hand = [fourHearts, fiveHearts, nineClubs, fiveClubs];

      test('keeps a cover to chain from while the table is quiet', () {
        final option = decide(
          temperament: CpuTemperament.daring,
          hand: hand,
          tableMelds: {
            PlayerSeat.west: [westRun],
          },
        );
        expect(option.finishes, isFalse);
        expect(option.holdsForFifty, isTrue);
        expect(
          option.kept.any((card) => card.id == nineClubs.id) ||
              option.kept.any((card) => card.id == fiveClubs.id),
          isTrue,
        );
      });

      test('lays both covers and sits on one card when a seat is close', () {
        final option = decide(
          temperament: CpuTemperament.balanced,
          hand: hand,
          opponentCards: 2,
          tableMelds: {
            PlayerSeat.west: [westRun],
          },
        );
        expect(option.kept, hasLength(1));
        expect(
          option.played.map((card) => card.id),
          containsAll([nineClubs.id, fiveClubs.id]),
        );
      });
    });
  });
}

const _seat = PlayerSeat.east;
const _target = PlayerSeat.south;

CpuObservationFacts _observation({
  required List<HareegCard> ownHand,
  CpuTemperament temperament = CpuTemperament.balanced,
  int opponentCards = 8,
  int ownScore = 10,
  int targetScore = 0,
  int stockCount = 30,
  int roundNumber = 2,
  Map<PlayerSeat, List<PlacedMeld>> tableMelds = const {},
  List<HareegCard> discardPile = const [],
  int jokerCount = 0,
}) {
  return CpuObservationFacts(
    discardPile: discardPile,
    jokerCount: jokerCount,
    seat: _seat,
    ownHand: ownHand,
    handCounts: {
      for (final seat in PlayerSeat.values)
        if (seat != _seat) seat: opponentCards,
    },
    tableMelds: tableMelds,
    stockCount: stockCount,
    roundNumber: roundNumber,
    openingState: OpeningState(
      baseRequirement: 51,
      currentRequirement: 51,
      openedSeats: {...PlayerSeat.values},
    ),
    ownScore: ownScore,
    opponentScores: {_target: targetScore},
    temperament: temperament,
  );
}

HareegCard _card(CardRank rank, CardSuit suit, [int deckIndex = 0]) {
  return HareegCard.standard(rank: rank, suit: suit, deckIndex: deckIndex);
}

/// Offers [partitions] as the tier's ranked candidates, whatever is asked.
final class _FixedPartitions implements MeldPartitionView {
  const _FixedPartitions(this.partitions);

  final List<MeldPartition> partitions;

  @override
  Iterable<MeldPartition> enumerate({
    int maxPartitions = 32,
    int minMelds = 1,
    int maxMelds = 5,
    String? mustUseCardId,
    int? minTotalValue,
  }) => partitions;
}
