import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_round_reset.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_temperament.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';

import '../../scenario/classic_hareeg_scenario.dart';

const _c = CardSuit.clubs;
const _d = CardSuit.diamonds;
const _h = CardSuit.hearts;
const _s = CardSuit.spades;

HareegCard _card(CardRank rank, CardSuit suit, [int deck = 0]) =>
    HareegCard.standard(rank: rank, suit: suit, deckIndex: deck);

/// Four duplicate pairs and nothing that melds.
final _weak = [
  for (var deck = 0; deck < 2; deck++) ...[
    _card(CardRank.two, _c, deck),
    _card(CardRank.six, _d, deck),
    _card(CardRank.nine, _s, deck),
    _card(CardRank.king, _h, deck),
  ],
  _card(CardRank.four, _h),
  _card(CardRank.queen, _c),
  _card(CardRank.seven, _c),
  _card(CardRank.jack, _d),
  _card(CardRank.three, _s),
  _card(CardRank.eight, _h),
];

/// One laid run of 30, then loose cards: opens at 51 only with more.
final _middling = [
  _card(CardRank.ten, _h),
  _card(CardRank.jack, _h),
  _card(CardRank.queen, _h),
  _card(CardRank.five, _c),
  _card(CardRank.six, _c),
  _card(CardRank.two, _d),
  _card(CardRank.three, _d),
  _card(CardRank.eight, _s),
  _card(CardRank.nine, _s),
  _card(CardRank.king, _c),
  _card(CardRank.king, _d),
  _card(CardRank.seven, _d),
  _card(CardRank.two, _s),
  _card(CardRank.four, _h),
];

/// The run of 30 and two more melds: opens at once with most of the hand.
final _strong = [
  _card(CardRank.ten, _h),
  _card(CardRank.jack, _h),
  _card(CardRank.queen, _h),
  _card(CardRank.king, _c),
  _card(CardRank.king, _d),
  _card(CardRank.king, _s),
  _card(CardRank.five, _c),
  _card(CardRank.six, _c),
  _card(CardRank.seven, _c),
  _card(CardRank.two, _d),
  _card(CardRank.three, _d),
  _card(CardRank.eight, _s),
  _card(CardRank.nine, _s),
  _card(CardRank.four, _h),
];

bool _wants(
  List<HareegCard> hand,
  CpuDifficulty difficulty, {
  CpuTemperament temperament = CpuTemperament.balanced,
  int openingRequirement = 51,
  bool inDanger = false,
  bool requesterInDanger = false,
}) => CpuRoundReset.wantsNewHand(
  hand: hand,
  openingRequirement: openingRequirement,
  difficulty: difficulty,
  temperament: temperament,
  inDanger: inDanger,
  requesterInDanger: requesterInDanger,
);

ClassicHareegGameController _table({
  Map<PlayerSeat, List<HareegCard>> hands = const {},
  CpuDifficulty difficulty = CpuDifficulty.skilled,
  TableStrictness strictness = TableStrictness.standard,
  PlayerSeat starter = PlayerSeat.south,
  Map<PlayerSeat, int> scores = const {},
}) => ClassicHareegScenario.deal(
  setup: ClassicHareegSetup.defaults().copyWith(
    cpuDifficulty: difficulty,
    tableStrictness: strictness,
  ),
  hands: {for (final seat in PlayerSeat.values) seat: _strong, ...hands},
  starter: starter,
  scores: scores,
  // No match seed past round one, so every seat plays balanced.
  roundNumber: 2,
  roundResetsEnabled: true,
).controller;

void main() {
  group('the judge', () {
    test('drops a weak hand and keeps a strong one at every tier', () {
      for (final difficulty in CpuDifficulty.values) {
        for (final temperament in CpuTemperament.values) {
          expect(
            _wants(_weak, difficulty, temperament: temperament),
            isTrue,
            reason: '$difficulty $temperament',
          );
          expect(
            _wants(_strong, difficulty, temperament: temperament),
            isFalse,
            reason: '$difficulty $temperament',
          );
        }
      }
    });

    test('never wants a better hand replaced when it keeps the worse', () {
      for (final difficulty in CpuDifficulty.values) {
        for (final temperament in CpuTemperament.values) {
          final wants = [
            for (final hand in [_weak, _middling, _strong])
              _wants(hand, difficulty, temperament: temperament) ? 1 : 0,
          ];
          expect(wants, [...wants]..sort((a, b) => b - a));
        }
      }
    });

    test('Skilled sees working cards that Casual overlooks', () {
      // Two small melds and developing pairs: far from opening, near a finish.
      final small = [
        for (final suit in [_c, _d, _s]) _card(CardRank.two, suit),
        for (final suit in [_c, _d, _s]) _card(CardRank.four, suit),
        for (final suit in [_c, _d, _s]) _card(CardRank.six, suit),
        _card(CardRank.eight, _h),
        _card(CardRank.nine, _h),
        _card(CardRank.queen, _c),
        _card(CardRank.queen, _d),
        _card(CardRank.jack, _s),
      ];
      expect(_wants(small, CpuDifficulty.casual), isTrue);
      expect(_wants(small, CpuDifficulty.skilled), isFalse);
    });

    test('a higher opening requirement makes the same hand weaker', () {
      expect(_wants(_strong, CpuDifficulty.casual), isFalse);
      expect(
        _wants(_strong, CpuDifficulty.casual, openingRequirement: 120),
        isTrue,
      );
    });

    test('temperament only leans one way', () {
      for (final difficulty in CpuDifficulty.values) {
        for (final requirement in [30, 40, 51, 60, 75, 90, 120]) {
          bool wants(CpuTemperament temperament) => _wants(
            _middling,
            difficulty,
            temperament: temperament,
            openingRequirement: requirement,
          );
          if (wants(CpuTemperament.daring)) {
            expect(wants(CpuTemperament.balanced), isTrue);
          }
          if (wants(CpuTemperament.balanced)) {
            expect(wants(CpuTemperament.cautious), isTrue);
          }
        }
      }
    });
  });

  group('at the table', () {
    test('votes read only the voter\'s own hand', () {
      Map<PlayerSeat, bool> votes(Map<PlayerSeat, List<HareegCard>> hands) =>
          CpuRoundReset.votesFor(
            _table(hands: hands),
            requester: PlayerSeat.south,
          );
      final base = votes({PlayerSeat.south: _weak, PlayerSeat.east: _weak});
      expect(base, {
        PlayerSeat.east: true,
        PlayerSeat.north: false,
        PlayerSeat.west: false,
      });
      // Swap every other hand: East's vote stays.
      final swapped = votes({
        PlayerSeat.south: _strong,
        PlayerSeat.east: _weak,
        PlayerSeat.north: _weak,
        PlayerSeat.west: _middling,
      });
      expect(swapped[PlayerSeat.east], base[PlayerSeat.east]);
      expect(swapped[PlayerSeat.north], isTrue);
    });

    test('strictness makes no difference and the person votes for itself', () {
      for (final strictness in TableStrictness.values) {
        final votes = CpuRoundReset.votesFor(
          _table(hands: {PlayerSeat.west: _weak}, strictness: strictness),
          requester: PlayerSeat.east,
        );
        expect(votes, {PlayerSeat.north: false, PlayerSeat.west: true});
      }
    });

    test('CPUs ask from the starter onward, each once', () {
      final table = _table(
        hands: {
          PlayerSeat.east: _weak,
          PlayerSeat.north: _weak,
          PlayerSeat.south: _weak,
        },
        starter: PlayerSeat.north,
      );
      final asked = <PlayerSeat>[];
      while (true) {
        final requester = CpuRoundReset.nextRequester(table);
        if (requester == null) break;
        asked.add(requester);
        table.resolveRoundReset(
          requester: requester,
          votes: {
            for (final seat in table.roundResetVotersFor(requester))
              seat: false,
          },
        );
      }
      // The person at South is never asked for; West has nothing to ask with.
      expect(asked, [PlayerSeat.north, PlayerSeat.east]);
    });

    test('a qualifying hand worth keeping does not ask', () {
      final qualifyingButStrong = [
        for (var deck = 0; deck < 2; deck++)
          for (final rank in [
            CardRank.ten,
            CardRank.jack,
            CardRank.queen,
            CardRank.king,
          ])
            _card(rank, _h, deck),
        ..._strong.skip(6).take(6),
      ];
      final table = _table(hands: {PlayerSeat.east: qualifyingButStrong});
      expect(table.canRequestRoundReset(PlayerSeat.east), isTrue);
      expect(CpuRoundReset.nextRequester(table), isNull);
    });

    test('only Expert votes by the scores', () {
      // A hand close enough to Expert's line for the scores to decide.
      Map<CpuDifficulty, Set<bool>> seen() => {
        for (final difficulty in CpuDifficulty.values)
          difficulty: {
            for (final scores in const [
              <PlayerSeat, int>{},
              {PlayerSeat.east: 25},
              {PlayerSeat.south: 25},
            ])
              CpuRoundReset.votesFor(
                _table(
                  hands: {PlayerSeat.east: _middling},
                  difficulty: difficulty,
                  scores: scores,
                ),
                requester: PlayerSeat.south,
              )[PlayerSeat.east]!,
          },
      };
      final votes = seen();
      expect(votes[CpuDifficulty.beginner], hasLength(1));
      expect(votes[CpuDifficulty.casual], hasLength(1));
      expect(votes[CpuDifficulty.skilled], hasLength(1));
      expect(votes[CpuDifficulty.expert], {true, false});
      expect(_wants(_middling, CpuDifficulty.expert, inDanger: true), isTrue);
      expect(
        _wants(_middling, CpuDifficulty.expert, requesterInDanger: true),
        isFalse,
      );
    });

    test('a saved and resumed table votes the same', () {
      final table = _table(
        hands: {PlayerSeat.east: _weak, PlayerSeat.north: _middling},
        difficulty: CpuDifficulty.expert,
      );
      final resumed = ClassicHareegGameController.fromSnapshot(
        ClassicHareegMatchSnapshot.fromJson(
          table.toPositionSnapshot().toJson(),
        ),
        roundResetsEnabled: true,
      );
      expect(
        CpuRoundReset.votesFor(resumed, requester: PlayerSeat.south),
        CpuRoundReset.votesFor(table, requester: PlayerSeat.south),
      );
    });
  });
}
