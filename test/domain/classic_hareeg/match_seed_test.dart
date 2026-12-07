import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_flow.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_round.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/classic_hareeg_rules.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/match_progression_rules.dart';

void main() {
  group('match seed', () {
    final setup = ClassicHareegSetup.defaults();

    test('is the first round seed and survives a save', () {
      final controller = ClassicHareegGameController.fromRound(
        ClassicHareegRound.deal(setup: setup, seed: 42),
      );
      expect(controller.matchSeed, 42);

      final saved = ClassicHareegMatchSnapshot.fromJson(
        controller.toSnapshot().toJson(),
      );
      expect(saved.matchSeed, 42);
      expect(ClassicHareegGameController.fromSnapshot(saved).matchSeed, 42);
    });

    test('carries into the next round, whose deal seed differs', () {
      final flow = ClassicHareegMatchFlow(
        setup: setup,
        rules: ClassicHareegRules.defaults(),
        scores: const {
          PlayerSeat.south: 0,
          PlayerSeat.east: 0,
          PlayerSeat.north: 0,
          PlayerSeat.west: 0,
        },
        activeSeats: const [
          PlayerSeat.south,
          PlayerSeat.east,
          PlayerSeat.north,
          PlayerSeat.west,
        ],
        currentStarter: PlayerSeat.south,
        roundNumber: 1,
        matchSeed: 42,
      );
      final next = flow.nextRoundSnapshotFor(
        roundResult: const RoundProgressResult(
          type: RoundOutcomeType.normalFinish,
          winner: PlayerSeat.south,
          remainingCardCounts: {
            PlayerSeat.south: 0,
            PlayerSeat.east: 3,
            PlayerSeat.north: 4,
            PlayerSeat.west: 5,
          },
        ),
      )!;

      expect(next.matchSeed, 42);
      expect(next.seed, isNot(42));
    });

    test('an older save recovers it on the first round only', () {
      final controller = ClassicHareegGameController.fromRound(
        ClassicHareegRound.deal(setup: setup, seed: 42),
      );
      final legacy = controller.toSnapshot().toJson()..remove('matchSeed');

      final firstRound = ClassicHareegMatchSnapshot.fromJson(legacy);
      expect(firstRound.matchSeed, isNull);
      expect(
        ClassicHareegGameController.fromSnapshot(firstRound).matchSeed,
        42,
      );

      final laterRound = ClassicHareegMatchSnapshot.fromJson({
        ...legacy,
        'roundNumber': 3,
      });
      expect(
        ClassicHareegGameController.fromSnapshot(laterRound).matchSeed,
        isNull,
      );
    });
  });
}
