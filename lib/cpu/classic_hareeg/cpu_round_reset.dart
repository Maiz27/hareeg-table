import '../../domain/classic_hareeg/analysis/partial_hand_groups.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import '../../domain/classic_hareeg/models/classic_hareeg_setup.dart';
import '../../domain/classic_hareeg/models/player_seat.dart';
import '../../domain/classic_hareeg/models/playing_card.dart';
import 'cpu_move_plan_pipeline.dart' show partialSoloValue;
import 'cpu_temperament.dart';

/// How CPU seats ask for, and vote on, a round reset.
///
/// One judgment drives both: would this seat rather have a new hand than the
/// one it holds? It is a pure function of the seat's own hand, public facts,
/// difficulty and temperament, so the same match always votes the same way.
/// Table strictness plays no part.
abstract final class CpuRoundReset {
  /// The next CPU seat that wants to ask for a reset, or null when none does.
  ///
  /// Seats ask one at a time from the starter onward in play order. A refused
  /// seat drops out, so calling this again after a refusal gives the next one.
  /// [humanSeats] are skipped.
  static PlayerSeat? nextRequester(
    ClassicHareegGameController controller, {
    Set<PlayerSeat> humanSeats = const {PlayerSeat.south},
  }) {
    final starter = controller.starter;
    for (final seat in [starter, ...controller.roundResetVotersFor(starter)]) {
      if (!humanSeats.contains(seat) &&
          controller.canRequestRoundReset(seat) &&
          _wantsNewHand(controller, seat)) {
        return seat;
      }
    }
    return null;
  }

  /// Every CPU vote on [requester]'s request, in play order after it (true
  /// agrees). Votes of [humanSeats] are left for the caller to add.
  static Map<PlayerSeat, bool> votesFor(
    ClassicHareegGameController controller, {
    required PlayerSeat requester,
    Set<PlayerSeat> humanSeats = const {PlayerSeat.south},
  }) {
    return {
      for (final seat in controller.roundResetVotersFor(requester))
        if (!humanSeats.contains(seat))
          seat: _wantsNewHand(controller, seat, requester: requester),
    };
  }

  static bool _wantsNewHand(
    ClassicHareegGameController controller,
    PlayerSeat seat, {
    PlayerSeat? requester,
  }) {
    final rules = controller.rules;
    // A seat this close goes out if it is caught with a full hand.
    final dangerScore = rules.eliminationScore - rules.cardsPerPlayer;
    bool inDanger(PlayerSeat seat) =>
        (controller.scores[seat] ?? 0) >= dangerScore;
    return wantsNewHand(
      hand: controller.handFor(seat),
      openingRequirement: controller.openingState.currentRequirement,
      difficulty: controller.setup.cpuDifficulty,
      temperament: CpuTemperament.forSeat(
        matchSeed: controller.matchSeed,
        seat: seat,
      ),
      inDanger: inDanger(seat),
      requesterInDanger: requester != null && inDanger(requester),
    );
  }

  /// Whether a seat holding [hand] would rather be dealt a new one.
  ///
  /// Beginner and Casual only see the melds they could lay now, against the
  /// [openingRequirement]. Beginner holds on to an outstanding hand and
  /// nothing less; Casual also keeps one that opens or nearly does. Skilled
  /// and Expert also weigh how much of the hand is working toward a finish.
  ///
  /// Expert alone reads the scores: [inDanger] (a bad round could eliminate
  /// it) makes it quicker to drop a doubtful hand, and [requesterInDanger]
  /// makes it slower to rescue the seat that asked.
  static bool wantsNewHand({
    required List<HareegCard> hand,
    required int openingRequirement,
    required CpuDifficulty difficulty,
    required CpuTemperament temperament,
    bool inDanger = false,
    bool requesterInDanger = false,
  }) {
    final split = splitForPartialGroups(hand);
    final laid = split.partition?.totalValue ?? 0;
    final opening = 100 * laid ~/ openingRequirement;

    final (strength, keepFrom) = switch (difficulty) {
      CpuDifficulty.beginner => (opening, 125),
      CpuDifficulty.casual => (opening, 80),
      CpuDifficulty.skilled => (_fullStrength(hand, split, opening), 58),
      CpuDifficulty.expert => (
        _fullStrength(hand, split, opening),
        55 +
            (inDanger ? _scorePressure : 0) -
            (requesterInDanger ? _scorePressure : 0),
      ),
    };
    // Close calls: a cautious seat takes the new hand, a daring one plays on.
    final lean = switch (temperament) {
      CpuTemperament.cautious => _closeCall,
      CpuTemperament.balanced => 0,
      CpuTemperament.daring => -_closeCall,
    };
    return strength < keepFrom + lean;
  }

  static const _closeCall = 6;
  static const _scorePressure = 8;

  /// Hand strength from 0 to 100: half for how close it is to opening, half
  /// for how many of its cards are working. A melded card or a joker counts in
  /// full, a card in a developing pair or run counts half, and a spare
  /// duplicate or loose card counts nothing.
  static int _fullStrength(
    List<HareegCard> hand,
    HandPartialSplit split,
    int opening,
  ) {
    if (hand.isEmpty) {
      return 100;
    }
    final groups = selectPartialGroups(
      cards: split.leftovers,
      hand: hand,
      soloValue: partialSoloValue,
    );
    var halfCards = 2 * (hand.length - split.leftovers.length);
    for (final group in groups) {
      if (group.isDeveloping) {
        halfCards += group.cards.length;
      } else if (group.cards.single.isJoker) {
        halfCards += 2;
      }
    }
    return (opening > 100 ? 100 : opening) ~/ 2 + 25 * halfCards ~/ hand.length;
  }
}
