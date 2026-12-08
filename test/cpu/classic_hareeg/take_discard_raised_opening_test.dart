import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/cpu/classic_hareeg/casual_cpu_move_planner.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_move_plan.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_observation.dart';
import 'package:hareeg_table/cpu/classic_hareeg/expert_cpu_move_planner.dart';
import 'package:hareeg_table/cpu/classic_hareeg/skilled_cpu_move_planner.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_round.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/opening_rules.dart';

/// From a played match: two seats have opened, raising the requirement to 70.
/// East holds 10♥ J♥ Q♥ A♥, 8♣ 8♠ and a joker among loose cards, and South
/// throws K♥. Taking it opens East for 74 (10♥–A♥ natural, 8♣ 8♠ joker);
/// drawing leaves East unable to open unless the stock is kind, and if it is
/// the joker ends up standing in for the K♥ that was on offer.
const _cpu = PlayerSeat.east;

HareegCard _card(CardRank rank, CardSuit suit) =>
    HareegCard.standard(rank: rank, suit: suit, deckIndex: 7);

final _hand = [
  _card(CardRank.nine, CardSuit.clubs),
  _card(CardRank.eight, CardSuit.clubs),
  _card(CardRank.jack, CardSuit.hearts),
  _card(CardRank.three, CardSuit.clubs),
  _card(CardRank.queen, CardSuit.spades),
  _card(CardRank.four, CardSuit.clubs),
  HareegCard.standard(rank: CardRank.four, suit: CardSuit.clubs, deckIndex: 8),
  _card(CardRank.three, CardSuit.hearts),
  _card(CardRank.queen, CardSuit.hearts),
  _card(CardRank.eight, CardSuit.spades),
  _card(CardRank.ace, CardSuit.hearts),
  _card(CardRank.ten, CardSuit.spades),
  _card(CardRank.ten, CardSuit.hearts),
  const HareegCard.joker(deckIndex: 7, jokerIndex: 0),
];
final _kingOfHearts = _card(CardRank.king, CardSuit.hearts);

ClassicHareegGameController _controller() {
  final setup = ClassicHareegSetup.defaults();
  final round = ClassicHareegRound.deal(setup: setup, seed: 5);
  return ClassicHareegGameController.fromSnapshot(
    ClassicHareegMatchSnapshot(
      setup: setup,
      hands: {...round.hands, _cpu: _hand},
      stock: round.stock,
      discardPile: [...round.discardPile, _kingOfHearts],
      starter: round.starter,
      currentSeat: _cpu,
      turnPhase: TurnPhase.draw,
      savedAt: DateTime.utc(2026, 12, 8),
      openingState: const OpeningState(
        baseRequirement: 51,
        currentRequirement: 70,
        openedSeats: {PlayerSeat.south, PlayerSeat.west},
      ),
      previousDiscardSeat: _cpu.previousAntiClockwise,
      roundNumber: 4,
    ),
  );
}

ClassicHareegCpuMovePlan _plan(
  ClassicHareegGameController controller,
  CpuDifficulty difficulty,
) {
  final observation = LiveCpuObservation(
    controller: controller,
    seat: _cpu,
    legalActionIds: controller.legalActionIdsFor(_cpu),
    difficulty: difficulty,
  );
  return switch (difficulty) {
    CpuDifficulty.casual => const CasualCpuMovePlanner().plan(observation),
    CpuDifficulty.skilled => const SkilledCpuMovePlanner().plan(observation),
    CpuDifficulty.expert => const ExpertCpuMovePlanner().plan(observation),
    CpuDifficulty.beginner => throw UnsupportedError('not covered'),
  };
}

void main() {
  for (final level in [
    CpuDifficulty.casual,
    CpuDifficulty.skilled,
    CpuDifficulty.expert,
  ]) {
    test('${level.name} takes a discard that opens it at a raised '
        'requirement, and lays it in place of the joker', () {
      final controller = _controller();
      final take = _plan(controller, level);
      expect(take.scenario, ClassicHareegCpuMoveScenario.takeDiscard);
      expect(controller.applyAction(take.actionId!).isSuccess, isTrue);

      final open = _plan(controller, level);
      expect(controller.applyAction(open.actionId!).isSuccess, isTrue);
      final laid = [
        for (final meld in controller.tableMeldsFor(_cpu)) ...meld.cards,
      ];
      expect(laid.map((card) => card.id), contains(_kingOfHearts.id));
      expect(controller.openingState.openedSeats, contains(_cpu));
    });
  }
}
