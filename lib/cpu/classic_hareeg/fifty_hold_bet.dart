import '../../domain/classic_hareeg/game/classic_hareeg_fifty_claim_planner.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_finish_planner.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_round.dart';
import '../../domain/classic_hareeg/models/player_seat.dart';
import '../../domain/classic_hareeg/models/playing_card.dart';
import '../../domain/classic_hareeg/rules/cover_rules.dart';
import '../../domain/classic_hareeg/rules/finish_rules.dart';
import '../../domain/classic_hareeg/rules/opening_rules.dart';
import 'cpu_observation.dart';

/// The odds behind keeping [cardsKept] cards in hand at the end of a turn.
///
/// Probabilities cover one rotation, until the seat's next turn: the bet is
/// weighed again every turn, so waiting is only ever committed one rotation
/// at a time.
class FiftyHoldOdds {
  /// Creates hold odds.
  const FiftyHoldOdds({
    required this.cardsKept,
    required this.fiftyOuts,
    required this.normalOuts,
    required this.unseenCards,
    required this.fiftyChance,
    required this.normalFinishChance,
    required this.caughtChance,
    required this.eliminatedIfCaught,
  });

  /// Odds of the turn that empties the hand: it finishes now.
  const FiftyHoldOdds.finish()
    : cardsKept = 0,
      fiftyOuts = 0,
      normalOuts = 0,
      unseenCards = 0,
      fiftyChance = 0,
      normalFinishChance = 1,
      caughtChance = 0,
      eliminatedIfCaught = false;

  /// Cards left in hand when the turn ends.
  final int cardsKept;

  /// Unseen cards that, thrown by the seat before, would make a Fifty.
  final int fiftyOuts;

  /// Unseen cards that, drawn from the stock, would let the seat go out.
  final int normalOuts;

  /// Cards the seat has not seen: the stock plus every other hand.
  final int unseenCards;

  /// Chance the seat before throws a card that makes a Fifty, with nobody
  /// going out first.
  final double fiftyChance;

  /// Chance the seat's next draw lets it go out normally instead.
  final double normalFinishChance;

  /// Chance another seat goes out before the seat's next turn and catches the
  /// kept cards.
  final double caughtChance;

  /// Whether being caught with the kept cards would eliminate the seat.
  final bool eliminatedIfCaught;

  /// Whether a Fifty is possible at all with the kept cards.
  bool get fiftyReachable => fiftyOuts > 0;
}

/// One way to end the turn: lay [played], throw [discard], keep [kept].
class EndgameKeepOption {
  /// Creates a keep option.
  const EndgameKeepOption({
    required this.kept,
    required this.played,
    required this.discard,
    required this.odds,
    required this.expectedPoints,
    this.covers = const [],
    this.melds = const [],
  });

  /// Cards still in hand after the turn. Empty when the turn finishes.
  final List<HareegCard> kept;

  /// Cards laid on the table this turn, as melds or covers.
  final List<HareegCard> played;

  /// Where [played]'s covers go, in play order. A card can fit more than one
  /// meld, and only the planned one may leave the next card a place (9♣ then
  /// 10♣ both onto 6-7-8♣), so a move toward this option follows them.
  final List<ClassicHareegFinishPlanCover> covers;

  /// The fresh melds [played] forms. The same cards can often be grouped
  /// another way (7♣ 8♣ 9♣ instead of three sevens), and only this grouping
  /// is proven to leave the rest of the plan a place.
  final List<PlacedMeld> melds;

  /// The card that ends the turn (the final discard when [finishes]).
  final HareegCard discard;

  /// The odds behind keeping [kept].
  final FiftyHoldOdds odds;

  /// Expected change to the seat's own score, weighed by its temperament.
  /// Lower is better; going out now is exactly −1.
  final double expectedPoints;

  /// Whether this option empties the hand this turn.
  bool get finishes => kept.isEmpty;

  /// Whether this option keeps cards to wait for a Fifty.
  bool get holdsForFifty => !finishes && odds.fiftyReachable;

  /// Whether [cardId] stays in hand under this option.
  bool keeps(String cardId) => kept.any((card) => card.id == cardId);
}

/// How a CPU tier weighs the endgame bet.
class EndgameBetProfile {
  /// Creates a bet profile.
  const EndgameBetProfile({this.riskScale = 1, this.guardsJokers = false});

  /// Multiplier on the temperament's risk weight; a tier that plays more
  /// conservatively passes above 1.
  final double riskScale;

  /// Whether the tier never lays a joker unless the turn goes out: a held
  /// joker is the strongest finish and Fifty card it has.
  final bool guardsJokers;
}

/// Weighs how to end an endgame turn: go out now, keep cards to chase a
/// Fifty, or shed down to fewer cards.
///
/// A Fifty pays −3 instead of −1 (−1 either way in the first dealt round) and
/// puts +3 on the seat before, whose discard the claim takes. Holding risks
/// another seat going out first, which costs one point per card kept, and the
/// match when that pushes the seat to elimination. The seat's
/// [CpuTemperament] sets how heavily that risk counts.
///
/// Each option is weighed over one rotation, until the seat's next turn,
/// because the seat weighs it again then: a hand still shaped to go out can
/// go out next turn instead, so holding it costs only the chance that someone
/// else goes out first. The odds come from counting outs: the unseen cards
/// that would make the Fifty (thrown by the seat before) or a normal finish
/// (drawn), over every card the seat has not seen.
///
/// Runs only for an opened seat in its action phase with at most
/// [maxHandSize] cards and no pending discard: past that the option space is
/// too large to weigh every turn, and a seat that far from going out has no
/// finish to hold.
abstract final class FiftyHoldBet {
  /// Largest hand, counting the drawn card, the bet weighs.
  static const maxHandSize = 6;

  /// Extra cost, in points, of being caught when that eliminates the seat.
  static const eliminationCost = 10;

  /// Weight on the +3 a Fifty puts on the seat before when that +3 does not
  /// eliminate them (one that does is worth [eliminationCost]).
  static const plainTargetWeight = 0.25;

  /// Points from elimination at which every point on the seat's own score
  /// counts double.
  static const nearEliminationMargin = 6;

  /// Deck index given to the hypothetical cards the odds test. Real decks
  /// never reach it, so a test card never shares an id with a real one.
  static const _probeDeckIndex = 9999;

  /// The best way to end this turn, or null when the bet does not apply.
  ///
  /// [discardPreference] lists the seat's legal plain discards by card id,
  /// best first (the tier's own discard ranking): the bet decides what to lay
  /// and whether to go out, and leaves which card to throw to that ranking.
  /// [profile] is the tier's way of weighing the bet.
  static EndgameKeepOption? choose(
    CpuObservation observation, {
    required List<String> discardPreference,
    EndgameBetProfile profile = const EndgameBetProfile(),
  }) {
    return best(
      optionsFor(
        observation,
        discardPreference: discardPreference,
        profile: profile,
      ),
    );
  }

  /// Whether the bet weighs [observation]'s turn at all.
  static bool appliesTo(CpuObservation observation) {
    final cards = observation.ownHand.length;
    return observation.ownHasOpened() &&
        observation.turnPhase == TurnPhase.action &&
        observation.pendingDiscard == null &&
        !observation.ownIsFiftyProofTurn &&
        cards >= 2 &&
        cards <= maxHandSize;
  }

  /// The option with the lowest expected points; the first listed on a tie,
  /// so the choice is stable. Null when [options] is empty.
  static EndgameKeepOption? best(List<EndgameKeepOption> options) {
    if (options.isEmpty) {
      return null;
    }
    var best = options.first;
    for (final option in options.skip(1)) {
      if (option.expectedPoints < best.expectedPoints) {
        best = option;
      }
    }
    return best;
  }

  /// Every legal way to end the turn, scored: one option per set of cards
  /// laid this turn. Empty when the bet does not apply to [observation].
  ///
  /// Going out comes first (best-ranked final discard first) so a tie keeps
  /// the finish. When the seat's temperament
  /// [CpuTemperament.vetoesEliminationRisk], options that keep cards it could
  /// be eliminated holding are left out, unless nothing else is left: a seat
  /// that cannot go out and must keep enough to be eliminated still has to
  /// end its turn.
  static List<EndgameKeepOption> optionsFor(
    CpuObservation observation, {
    required List<String> discardPreference,
    EndgameBetProfile profile = const EndgameBetProfile(),
  }) {
    if (!appliesTo(observation)) {
      return const [];
    }
    final hand = observation.ownHand;

    int rank(HareegCard card) {
      final index = discardPreference.indexOf(card.id);
      return index < 0 ? discardPreference.length : index;
    }

    final context = _BetContext(observation, riskScale: profile.riskScale);
    final finishes = <EndgameKeepOption>[];
    final holds = <EndgameKeepOption>[];
    final playMasks = 1 << hand.length;
    for (var mask = 0; mask < playMasks; mask += 1) {
      final played = <HareegCard>[];
      final rest = <HareegCard>[];
      for (var index = 0; index < hand.length; index += 1) {
        ((mask & (1 << index)) != 0 ? played : rest).add(hand[index]);
      }
      if (rest.isEmpty) {
        continue;
      }
      if (rest.length == 1) {
        final discard = rest.single;
        final after = context.layoutAfter(const [], played, discard);
        if (after != null) {
          finishes.add(
            EndgameKeepOption(
              kept: const [],
              played: List.unmodifiable(played),
              discard: discard,
              odds: const FiftyHoldOdds.finish(),
              expectedPoints: context.finishPoints,
              covers: after.covers,
              melds: after.melds,
            ),
          );
        }
        continue;
      }
      if (profile.guardsJokers && played.any((card) => card.isJoker)) {
        continue;
      }
      // The card thrown is the tier's best-ranked legal discard that still
      // lets the rest of [played] go down this turn.
      final candidates = [
        for (final card in rest)
          if (discardPreference.contains(card.id)) card,
      ]..sort((left, right) => rank(left).compareTo(rank(right)));
      for (final discard in candidates) {
        final kept = [
          for (final card in rest)
            if (card.id != discard.id) card,
        ];
        final after = context.layoutAfter(kept, played, discard);
        if (after == null) {
          continue;
        }
        final odds = context.oddsFor(kept, after.layout);
        holds.add(
          EndgameKeepOption(
            kept: List.unmodifiable(kept),
            played: List.unmodifiable(played),
            discard: discard,
            odds: odds,
            expectedPoints: context.expectedPoints(odds),
            covers: after.covers,
            melds: after.melds,
          ),
        );
        break;
      }
    }

    finishes.sort(
      (left, right) => rank(left.discard).compareTo(rank(right.discard)),
    );
    final safeHolds = [
      for (final option in holds)
        if (!option.odds.eliminatedIfCaught) option,
    ];
    final vetoed =
        observation.temperament.vetoesEliminationRisk &&
        (finishes.isNotEmpty || safeHolds.isNotEmpty);
    return [...finishes, ...(vetoed ? safeHolds : holds)];
  }

  static String _keyOf(List<HareegCard> cards) {
    return (cards.map((card) => card.id).toList()..sort()).join('|');
  }

  /// Chance an opponent holding [cards] cards goes out on its turn.
  static double goOutChance({required int cards, required bool opened}) {
    if (!opened) {
      // An unopened seat needs a whole-hand finish to go out.
      return 0.02;
    }
    // Fewer cards, fewer that must all go down in one turn. Rough table-play
    // rates, not a derivation: one card goes out when either it or the drawn
    // card lays off; seven or more rarely all go down at once.
    return switch (cards) {
      <= 1 => 0.5,
      2 => 0.3,
      3 => 0.2,
      4 => 0.12,
      5 => 0.07,
      6 => 0.04,
      <= 9 => 0.015,
      _ => 0.005,
    };
  }
}

/// The table as a hold option leaves it: the melds and covers it lays this
/// turn are on it, so they change what counts as a cover and where a later
/// card can go.
class _TableLayout {
  _TableLayout(this.tableMelds)
    : coverTargets = ClassicHareegFinishCoverTarget.allFrom(tableMelds),
      meldCards = [
        for (final melds in tableMelds.values)
          for (final meld in melds) meld.cards,
      ];

  /// [base] after laying [parts] from [seat]'s hand: covers extend their
  /// table melds (cards appended in play order, as the engine places them)
  /// and fresh melds join the seat's lane.
  factory _TableLayout.after(
    Map<PlayerSeat, List<PlacedMeld>> base,
    PlayerSeat seat,
    ClassicHareegFinishPlanParts parts,
  ) {
    final melds = {
      for (final entry in base.entries) entry.key: [...entry.value],
    };
    for (final cover in parts.covers) {
      final lane = melds[cover.targetSeat];
      if (lane == null || cover.meldIndex >= lane.length) continue;
      lane[cover.meldIndex] = PlacedMeld.fromCards([
        ...lane[cover.meldIndex].cards,
        ...cover.cards,
      ]);
    }
    melds.putIfAbsent(seat, () => []).addAll(parts.melds);
    return _TableLayout(melds);
  }

  final Map<PlayerSeat, List<PlacedMeld>> tableMelds;
  final List<ClassicHareegFinishCoverTarget> coverTargets;
  final List<List<HareegCard>> meldCards;

  /// Identifies the layout for memoising odds over it.
  late final String key = [
    for (final meld in meldCards) FiftyHoldBet._keyOf(meld),
  ].join('/');

  /// Whether [card] may leave a hand as a plain (non-final) discard here: the
  /// engine refuses a joker, a cover, and a card a table joker stands in for.
  bool allowsPlainDiscard(HareegCard card) {
    if (card.isJoker ||
        ClassicHareegCoverRules.isAnyCover(
          tableMelds: meldCards,
          candidate: card,
        )) {
      return false;
    }
    final identity = card.identity;
    return !meldCards.any(
      (meld) => meld.any(
        (tableCard) =>
            tableCard.isJoker && tableCard.representedIdentity == identity,
      ),
    );
  }
}

class _BetContext {
  _BetContext(this.observation, {required this.riskScale})
    : table = _TableLayout(observation.tableMelds) {
    _countUnseen();
  }

  final CpuObservation observation;
  final double riskScale;

  /// The table as it stands before the turn.
  final _TableLayout table;
  final Map<CardIdentity, int> _unseen = {};
  int _unseenTotal = 0;

  /// Jokers not in hand, on the table or in the discard pile: still in the
  /// stock or another hand, so the seat can draw one.
  int _unseenJokers = 0;
  final Map<String, FiftyHoldOdds> _oddsMemo = {};

  void _countUnseen() {
    final seen = <CardIdentity, int>{};
    var seenJokers = 0;
    void see(HareegCard card) {
      if (card.isJoker) {
        seenJokers += 1;
        return;
      }
      final identity = card.identity;
      if (identity != null) {
        seen[identity] = (seen[identity] ?? 0) + 1;
      }
    }

    observation.ownHand.forEach(see);
    observation.discardPile.forEach(see);
    for (final meld in table.meldCards) {
      meld.forEach(see);
    }
    for (final suit in CardSuit.values) {
      for (final rank in CardRank.values) {
        final identity = CardIdentity(rank: rank, suit: suit);
        final left = observation.deckCopyCount - (seen[identity] ?? 0);
        if (left > 0) {
          _unseen[identity] = left;
          _unseenTotal += left;
        }
      }
    }
    final jokersLeft = observation.jokerCount - seenJokers;
    _unseenJokers = jokersLeft > 0 ? jokersLeft : 0;
  }

  /// The table after a turn that lays [played], keeps [kept] and ends on
  /// [discard], or null when no such turn is legal.
  ({
    _TableLayout layout,
    List<ClassicHareegFinishPlanCover> covers,
    List<PlacedMeld> melds,
  })?
  layoutAfter(
    List<HareegCard> kept,
    List<HareegCard> played,
    HareegCard discard,
  ) {
    final parts = played.isEmpty
        ? (
            melds: const <PlacedMeld>[],
            covers: const <ClassicHareegFinishPlanCover>[],
          )
        : ClassicHareegFinishPlanner([
            ...played,
            discard,
          ], coverTargets: table.coverTargets).planWithout(discard);
    if (parts == null) {
      return null;
    }
    if (kept.isEmpty) {
      // Going out: every other card laid, the final discard may be anything.
      final valid = ClassicHareegFinishRules.validateFinish(
        playedMelds: ClassicHareegFinishPlan(
          melds: parts.melds,
          covers: parts.covers,
          finalDiscard: discard,
        ).allPlayedMelds,
        finalDiscard: discard,
        playerOpened: true,
        source: FinishCardSource.stock,
      ).isValid;
      return valid
          ? (layout: table, covers: parts.covers, melds: parts.melds)
          : null;
    }
    // The throw is judged against the table the plays leave: laying 9♣ on
    // 6-7-8♣ turns a held 10♣ into a cover that can no longer be thrown.
    final after = played.isEmpty
        ? table
        : _TableLayout.after(observation.tableMelds, observation.seat, parts);
    return after.allowsPlainDiscard(discard)
        ? (layout: after, covers: parts.covers, melds: parts.melds)
        : null;
  }

  /// Odds of keeping [kept] with the table as [layout] leaves it.
  FiftyHoldOdds oddsFor(List<HareegCard> kept, _TableLayout layout) {
    if (kept.isEmpty) {
      return const FiftyHoldOdds.finish();
    }
    final key = '${FiftyHoldBet._keyOf(kept)}#${layout.key}';
    return _oddsMemo[key] ??= _computeOdds(kept, layout);
  }

  FiftyHoldOdds _computeOdds(List<HareegCard> kept, _TableLayout layout) {
    final chainStarter = kept.any(
      (card) =>
          card.isJoker ||
          ClassicHareegCoverRules.isAnyCover(
            tableMelds: layout.meldCards,
            candidate: card,
          ),
    );
    final fiftyPossible =
        kept.length >= 3 || (kept.length == 2 && chainStarter);

    var fiftyOuts = 0;
    var normalOuts = 0;
    for (final entry in _unseen.entries) {
      final probe = HareegCard.standard(
        rank: entry.key.rank,
        suit: entry.key.suit,
        deckIndex: FiftyHoldBet._probeDeckIndex,
      );
      if (fiftyPossible && _makesFifty(kept, probe, layout)) {
        fiftyOuts += entry.value;
      }
      if (_makesNormalFinish(kept, probe, layout)) {
        normalOuts += entry.value;
      }
    }
    // A drawn joker is an out too when it completes the hand. It is never a
    // Fifty out: the seat before cannot throw a joker as a plain discard.
    if (_unseenJokers > 0 &&
        _makesNormalFinish(
          kept,
          const HareegCard.joker(
            deckIndex: FiftyHoldBet._probeDeckIndex,
            jokerIndex: 0,
          ),
          layout,
        )) {
      normalOuts += _unseenJokers;
    }

    // One rotation: the bet is weighed again every turn, so it only ever
    // commits to waiting until the seat's next turn. The other seats play in
    // turn order, each may go out; the last of them is the seat whose discard
    // a Fifty claim takes; then the seat draws.
    final unseen = _unseenTotal;
    final opponents = observation.opponents;
    var survives = 1.0;
    for (final opponent in opponents) {
      survives *=
          1 -
          FiftyHoldBet.goOutChance(
            cards: observation.handCountFor(opponent),
            opened: observation.hasOpened(opponent),
          );
    }
    final caught = 1 - survives;
    // Each other seat draws before the seat's next turn. The seat before
    // throws after its own draw, so its discard comes while the stock lasts
    // that long; the seat's own draw needs one card more. The discard is
    // never a joker, so its odds run over the unseen standard cards; a draw
    // can also be one of the unseen jokers.
    final discardComes = observation.stockCount >= opponents.length;
    final drawComes = observation.stockCount > opponents.length;
    final drawPool = unseen + _unseenJokers;
    final fiftyOnDiscard = !discardComes || unseen == 0
        ? 0.0
        : fiftyOuts / unseen;
    final normalOnDraw = !drawComes || drawPool == 0
        ? 0.0
        : normalOuts / drawPool;
    final fifty = survives * fiftyOnDiscard;
    final normal = survives * (1 - fiftyOnDiscard) * normalOnDraw;

    return FiftyHoldOdds(
      cardsKept: kept.length,
      fiftyOuts: fiftyOuts,
      normalOuts: normalOuts,
      unseenCards: unseen,
      fiftyChance: fifty,
      normalFinishChance: normal,
      caughtChance: caught,
      eliminatedIfCaught:
          observation.ownScore + kept.length >=
          observation.eliminationThreshold,
    );
  }

  bool _makesFifty(
    List<HareegCard> kept,
    HareegCard thrown,
    _TableLayout layout,
  ) {
    // The seat before only throws what the engine lets it throw plainly: no
    // cover, no card a table joker stands in for.
    if (!layout.allowsPlainDiscard(thrown)) {
      return false;
    }
    return ClassicHareegFiftyClaimPlanner.finishPlanForClaim(
          hand: kept,
          discarded: thrown,
          playerOpened: true,
          coverTargets: layout.coverTargets,
        ) !=
        null;
  }

  bool _makesNormalFinish(
    List<HareegCard> kept,
    HareegCard drawn,
    _TableLayout layout,
  ) {
    final cards = [...kept, drawn];
    final planner = ClassicHareegFinishPlanner(
      cards,
      coverTargets: layout.coverTargets,
    );
    for (final finalDiscard in cards) {
      if (planner.planWithout(finalDiscard) != null) {
        return true;
      }
    }
    return false;
  }

  /// What one point on the seat's own score is worth: double once the seat
  /// is within [FiftyHoldBet.nearEliminationMargin] of elimination, where the
  /// gap between −3 and −1 (and every card caught) matters most.
  double get ownPointWeight =>
      observation.ownScore >=
          observation.eliminationThreshold - FiftyHoldBet.nearEliminationMargin
      ? 2
      : 1;

  /// Expected points of going out now.
  double get finishPoints => -ownPointWeight;

  /// Value of the +3 a Fifty puts on the seat before: the cost of an
  /// elimination when that +3 is what knocks them out (their cards alone,
  /// caught by a normal finish, would not), a small edge otherwise.
  double get targetValue {
    final opponents = observation.opponents;
    if (opponents.isEmpty) {
      return 0;
    }
    final target = opponents.last;
    final caughtScore =
        observation.scoreFor(target) + observation.handCountFor(target);
    final threshold = observation.eliminationThreshold;
    final knockout = caughtScore < threshold && caughtScore + 3 >= threshold;
    return knockout
        ? FiftyHoldBet.eliminationCost.toDouble()
        : 3 * FiftyHoldBet.plainTargetWeight;
  }

  double expectedPoints(FiftyHoldOdds odds) {
    if (odds.cardsKept == 0) {
      return finishPoints;
    }
    final own = ownPointWeight;
    final fiftyReward = observation.roundNumber == 1 ? 1 : 3;
    final gain =
        odds.fiftyChance * (fiftyReward * own + targetValue) +
        odds.normalFinishChance * own;
    final caughtCost =
        odds.cardsKept * own +
        (odds.eliminatedIfCaught ? FiftyHoldBet.eliminationCost : 0);
    final risk =
        odds.caughtChance *
        caughtCost *
        observation.temperament.riskWeight *
        riskScale;
    return risk - gain;
  }
}
