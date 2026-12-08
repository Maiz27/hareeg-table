import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/cpu/classic_hareeg/casual_cpu_move_planner.dart';
import 'package:hareeg_table/cpu/classic_hareeg/coaching/classic_hareeg_coaching_advisor.dart';
import 'package:hareeg_table/cpu/classic_hareeg/coaching/coaching_insight.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_move_plan.dart';
import 'package:hareeg_table/cpu/classic_hareeg/cpu_observation.dart';
import 'package:hareeg_table/cpu/classic_hareeg/expert_cpu_move_planner.dart';
import 'package:hareeg_table/cpu/classic_hareeg/priority_cpu_move_planner.dart';
import 'package:hareeg_table/cpu/classic_hareeg/skilled_cpu_move_planner.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_round.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/opening_rules.dart';
import 'package:hareeg_table/ui/features/game_table/meld_flight_controller.dart';

/// East holds 5♦ through K♦ and two loose cards. Laid whole, the run has two
/// open ends (4♦ and A♦); split, each piece has its own two.
const _cpu = PlayerSeat.east;

final _run = [
  for (final rank in [
    CardRank.five,
    CardRank.six,
    CardRank.seven,
    CardRank.eight,
    CardRank.nine,
    CardRank.ten,
    CardRank.jack,
    CardRank.queen,
    CardRank.king,
  ])
    HareegCard.standard(rank: rank, suit: CardSuit.diamonds, deckIndex: 7),
];
final _loose = [
  HareegCard.standard(rank: CardRank.two, suit: CardSuit.spades, deckIndex: 7),
  HareegCard.standard(rank: CardRank.three, suit: CardSuit.clubs, deckIndex: 7),
];

ClassicHareegGameController _controller({
  required bool opened,
  PlayerSeat seat = _cpu,
}) {
  final setup = ClassicHareegSetup.defaults();
  final round = ClassicHareegRound.deal(setup: setup, seed: 5);
  return ClassicHareegGameController.fromSnapshot(
    ClassicHareegMatchSnapshot(
      setup: setup,
      hands: {
        ...round.hands,
        seat: [..._run, ..._loose],
      },
      stock: round.stock,
      discardPile: round.discardPile,
      starter: round.starter,
      currentSeat: seat,
      turnPhase: TurnPhase.action,
      savedAt: DateTime.utc(2026, 12, 8),
      openingState: OpeningState(
        baseRequirement: 51,
        currentRequirement: 51,
        openedSeats: opened ? {seat} : const {},
      ),
      roundNumber: 2,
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
    CpuDifficulty.beginner => const PriorityCpuMovePlanner().plan(observation),
    CpuDifficulty.casual => const CasualCpuMovePlanner().plan(observation),
    CpuDifficulty.skilled => const SkilledCpuMovePlanner().plan(observation),
    CpuDifficulty.expert => const ExpertCpuMovePlanner().plan(observation),
  };
}

/// Plays the seat's meld actions until it plays something else, and returns
/// how many diamond runs it laid.
int _runsLaid(ClassicHareegGameController controller, CpuDifficulty level) {
  for (var step = 0; step < 6; step += 1) {
    final plan = _plan(controller, level);
    final id = plan.actionId;
    if (plan.scenario != ClassicHareegCpuMoveScenario.meldPlay || id == null) {
      break;
    }
    expect(controller.applyAction(id).isSuccess, isTrue, reason: id);
  }
  final runIds = {for (final card in _run) card.id};
  return controller
      .tableMeldsFor(_cpu)
      .where((meld) => meld.cards.any((card) => runIds.contains(card.id)))
      .length;
}

void main() {
  group('action ids that name their melds', () {
    test('round-trip their groups and flat card list', () {
      final id = ClassicHareegActionIds.playMeldGroupsActionId([
        ['a', 'b', 'c'],
        ['d', 'e', 'f'],
      ]);
      final action = ClassicHareegActionIds.describe(id);
      expect(action.kind, ClassicHareegActionKind.playMeld);
      expect(action.cardIds, ['a', 'b', 'c', 'd', 'e', 'f']);
      expect(action.meldGroups, [
        ['a', 'b', 'c'],
        ['d', 'e', 'f'],
      ]);
      expect(
        ClassicHareegActionIds.describe(
          ClassicHareegActionIds.playMeldActionId(['a', 'b', 'c']),
        ).meldGroups,
        isNull,
      );
    });

    test('the engine lays each named meld as its own run', () {
      final controller = _controller(opened: true);
      final whole = ClassicHareegActionIds.playMeldGroupsActionId([
        [for (final card in _run.take(4)) card.id],
        [for (final card in _run.skip(4)) card.id],
      ]);
      expect(controller.applyAction(whole).isSuccess, isTrue);
      expect(controller.tableMeldsFor(_cpu).map((meld) => meld.cards.length), [
        4,
        5,
      ]);
    });

    test('a plain selection of the same cards still goes down as one run', () {
      final controller = _controller(opened: true);
      final id = ClassicHareegActionIds.playMeldActionId([
        for (final card in _run) card.id,
      ]);
      expect(controller.applyAction(id).isSuccess, isTrue);
      expect(controller.tableMeldsFor(_cpu), hasLength(1));
    });

    test('rejects a named meld that is not a meld on its own', () {
      final controller = _controller(opened: true);
      final id = ClassicHareegActionIds.playMeldGroupsActionId([
        [for (final card in _run.take(2)) card.id],
        [for (final card in _run.skip(2)) card.id],
      ]);
      expect(controller.applyAction(id).isSuccess, isFalse);
      expect(controller.tableMeldsFor(_cpu), isEmpty);
    });
  });

  group('a long run', () {
    for (final opened in [true, false]) {
      final when = opened ? 'after opening' : 'when opening';

      // A beginner opens with the run whole; once open it plays the
      // engine's offered three-card runs one by one.
      if (!opened) {
        test('a beginner lays it whole $when', () {
          expect(
            _runsLaid(_controller(opened: opened), CpuDifficulty.beginner),
            1,
          );
        });
      }

      for (final level in [
        CpuDifficulty.casual,
        CpuDifficulty.skilled,
        CpuDifficulty.expert,
      ]) {
        test('${level.name} splits it for more open ends $when', () {
          expect(
            _runsLaid(_controller(opened: opened), level),
            greaterThanOrEqualTo(2),
          );
        });
      }
    }
  });

  group('a named split', () {
    final splitId = ClassicHareegActionIds.playMeldGroupsActionId([
      [for (final card in _run.take(4)) card.id],
      [for (final card in _run.skip(4)) card.id],
    ]);

    test('flies meld by meld, as the engine lays it', () async {
      final flights = MeldFlightController(
        handLookup: (seat, id) =>
            [..._run, ..._loose].where((card) => card.id == id).firstOrNull,
        existingMeldCardCounts: (_) => const [],
        isMounted: () => true,
      );
      expect(
        await flights.playMeld(
          seat: _cpu,
          actionId: splitId,
          flightDuration: Duration.zero,
          interSetDelay: Duration.zero,
        ),
        isTrue,
      );
      expect(flights.pendingFor(_cpu)!.map((meld) => meld.cards.length), [
        4,
        5,
      ]);
    });

    test('the coach rings the split the brain would lay', () {
      final controller = _controller(opened: true, seat: PlayerSeat.south);
      final meldHint =
          ClassicHareegCoachingAdvisor.adviseFor(
            controller,
            PlayerSeat.south,
          ).firstWhere(
            (insight) => insight.category == CoachingInsightCategory.playMeld,
          );
      final runIds = {for (final card in _run) card.id};
      final runGroups = meldHint.meldGroups
          .where((group) => group.every(runIds.contains))
          .toList();
      expect(runGroups.length, greaterThanOrEqualTo(2));
    });
  });
}
