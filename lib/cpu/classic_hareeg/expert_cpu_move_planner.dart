import '../../domain/classic_hareeg/models/player_seat.dart';
import '../../domain/classic_hareeg/models/playing_card.dart';
import '../../domain/classic_hareeg/rules/opening_rules.dart';
import 'cpu_move_plan.dart';
import 'cpu_move_plan_pipeline.dart';
import 'cpu_observation.dart';
import 'cpu_table_reading.dart';
import 'skilled_cpu_move_planner.dart';

part 'opponent_threat_profile.dart';

/// Why Expert holds a legal cover in hand instead of playing it.
///
/// Returned by [ExpertCpuMovePlanner.coverHoldReasonFor] so the coaching
/// advisor can narrate the brain's hold instead of staying silent about a
/// visibly coverable card.
enum CoverHoldReason {
  /// The cover card is a joker: never burn the strongest finish/Fifty asset
  /// on a non-finishing cover.
  jokerGuard,

  /// Endgame Fifty hold: the weighed bet keeps this card to wait for a Fifty,
  /// as part of the Fifty shape or as the chain starter the thrown card
  /// covers beside.
  fiftyDevelopment,

  /// The card extends the seat's OWN table run at an end: keep developing the
  /// run rather than burning the card early.
  ownRunExtension,
}

/// Expert CPU planner with offensive Fifty posture and opponent-aware defence.
///
/// This tier is a thin adapter — every stage of `plan()` runs in
/// [CpuMovePlanPipeline]; this class only supplies the per-stage scoring weights
/// for Expert's posture (opening-band push, interior-joker preference,
/// opponent-threat discard model, finish-gated joker replacement).
class ExpertCpuMovePlanner implements CpuMovePlanner {
  /// Creates an expert CPU move planner.
  const ExpertCpuMovePlanner();

  static const _partitionLimit = 256;

  /// How Expert weighs the endgame bet: the temperament's own risk weight,
  /// and a joker is laid only to go out.
  static const endgameBetProfile = EndgameBetProfile(guardsJokers: true);

  /// Stock size at or below which Expert switches to its endgame posture
  /// (shed pips into the table, deny pickups). Public so the coaching advisor
  /// can teach the same stage shift it plays.
  static const thinStockCount = 8;

  /// Score at or above which a seat is "near" elimination and Expert tightens
  /// its play. Public for the coaching advisor's score-posture teaching.
  static const highRiskScoreFloor = 25;

  /// Score at or above which an opponent becomes an elimination target.
  /// Public for the coaching advisor's score-posture teaching.
  static const eliminationTargetScoreFloor = 28;

  /// The weighed Fifty hold when Expert would pass up a finish it has this
  /// turn to chase a Fifty instead, or null when it goes out (or has no finish
  /// to pass up). Public so the coaching advisor narrates the same decision,
  /// odds included, instead of contradicting it with a bare "you can finish".
  ///
  /// The bet ([FiftyHoldBet]) weighs the −3 (and the +3 on [fiftyPunishTarget],
  /// the only seat a claim can punish) against the chance another seat goes
  /// out first, under the seat's temperament. Outside the bet's endgame window
  /// Expert never holds a finish.
  static EndgameKeepOption? fiftyHoldOverFinish(CpuObservation observation) {
    const pipeline = CpuMovePlanPipeline(_ExpertCpuPlanPolicy());
    if (!FiftyHoldBet.appliesTo(observation)) {
      return null;
    }
    final options = FiftyHoldBet.optionsFor(
      observation,
      profile: endgameBetProfile,
      discardPreference: [
        for (final candidate in pipeline.rankedDiscards(
          observation,
          CpuMovePlanPipeline.decodeLegalActions(observation),
        ))
          candidate.card.id,
      ],
    );
    if (!options.any((option) => option.finishes)) {
      return null;
    }
    final best = FiftyHoldBet.best(options);
    return best != null && best.holdsForFifty ? best : null;
  }

  /// The only seat a Fifty claimed by [observation]'s seat can punish: the
  /// active seat immediately before it in turn order, whose discard the claim
  /// would take. Null in the degenerate no-opponents state.
  static PlayerSeat? fiftyPunishTarget(CpuObservation observation) {
    final opponents = observation.opponents;
    return opponents.isEmpty ? null : opponents.last;
  }

  /// Why Expert would HOLD [cover] in hand instead of playing it, or null when
  /// it plays the cover. Public so the coaching advisor narrates the same hold
  /// the brain plays (the policy's boolean hook delegates to the same check).
  ///
  /// Pass [endgame] (from [endgameChoiceFor]) when asking about several
  /// covers of one observation, so the bet is weighed once.
  static CoverHoldReason? coverHoldReasonFor(
    CpuObservation observation,
    CpuLegalAction cover, {
    EndgameKnown? endgame,
  }) {
    return const _ExpertCpuPlanPolicy().coverHoldReasonFor(
      observation,
      cover,
      endgame: endgame,
    );
  }

  /// Expert's weighed endgame choice for [observation], as its plan reads it.
  static EndgameKnown endgameChoiceFor(CpuObservation observation) => (
    choice: const CpuMovePlanPipeline(
      _ExpertCpuPlanPolicy(),
    ).endgameChoice(observation),
  );

  static const _freshStockCount = 30;
  static const _benchmarkTarget = 75;
  static const _benchmarkFloor = 70;
  static const _benchmarkCeiling = 80;

  @override
  ClassicHareegCpuMovePlan plan(CpuObservation observation) {
    // Expert uses a larger partition fan-out cap than the pipeline default.
    return const CpuMovePlanPipeline(
      _ExpertCpuPlanPolicy(),
      partitionLimit: _partitionLimit,
    ).plan(observation);
  }
}

class _ExpertCpuPlanPolicy implements CpuPlanPolicy {
  const _ExpertCpuPlanPolicy();

  @override
  bool shouldClaimFifty(CpuObservation observation) {
    return shouldAttemptFiftyClaimFor(observation);
  }

  @override
  int comparePartitions(
    CpuObservation observation,
    MeldPartition left,
    MeldPartition right,
  ) {
    if (!observation.ownHasOpened()) {
      return _compareOpeningPartitions(observation, left, right);
    }

    final leftFinishes = left.cardsRemaining.length == 1;
    final rightFinishes = right.cardsRemaining.length == 1;
    final finishCompare = boolDesc(leftFinishes, rightFinishes);
    if (finishCompare != 0) {
      return finishCompare;
    }

    if (observation.stockCount <= ExpertCpuMovePlanner.thinStockCount) {
      final remainingCompare = _remainingPips(
        left,
      ).compareTo(_remainingPips(right));
      if (remainingCompare != 0) {
        return remainingCompare;
      }
    }

    final surfaceCompare = right.meldCount.compareTo(left.meldCount);
    if (surfaceCompare != 0) {
      return surfaceCompare;
    }

    final interiorCompare = _interiorJokerScore(
      right,
    ).compareTo(_interiorJokerScore(left));
    if (interiorCompare != 0) {
      return interiorCompare;
    }

    final jokerCompare = left.jokerCount.compareTo(right.jokerCount);
    if (jokerCompare != 0) {
      return jokerCompare;
    }

    final pipCompare = _remainingPips(left).compareTo(_remainingPips(right));
    if (pipCompare != 0) {
      return pipCompare;
    }

    final valueCompare = right.totalValue.compareTo(left.totalValue);
    if (valueCompare != 0) {
      return valueCompare;
    }

    return _partitionKey(left).compareTo(_partitionKey(right));
  }

  @override
  List<HareegCard> selectMeldCards(
    CpuObservation observation,
    MeldPartition partition,
  ) {
    return CpuMovePlanPipeline.cardsInHandOrder(
      observation,
      partition.cardsUsed,
    );
  }

  @override
  bool shouldTakeDiscard(CpuObservation observation) {
    // Call the shared predicate directly instead of recursing through
    // Skilled's full plan — that path re-enumerates partitions and rebuilds
    // threat profiles just to read this boolean.
    if (shouldTakeDiscardForObservationCore(
      observation,
      searchCap: ExpertCpuMovePlanner._partitionLimit,
    )) {
      return true;
    }
    // Defensive thin-stock pickup only makes sense if the seat has already
    // opened (or the pickup itself can satisfy opening). Picking up an
    // unusable discard pre-opening forces the rules engine to return it,
    // and the next draw choice will face the same discard top → loop.
    if (observation.stockCount > ExpertCpuMovePlanner.thinStockCount ||
        observation.topDiscard == null) {
      return false;
    }
    // The taken card still has to be played this turn: denying it to the
    // next seat is only worth it when it can go straight onto a table meld.
    // An unplayable pickup is handed back and the seat draws anyway.
    return canCoverWithTakenDiscard(observation);
  }

  @override
  EndgameBetProfile? endgameBetProfile(CpuObservation observation) {
    return ExpertCpuMovePlanner.endgameBetProfile;
  }

  @override
  bool gateJokerReplacement(CpuObservation observation) {
    // Eager: a valid swap is a free upgrade — the natural card moves onto the
    // table in the joker's spot, the freed joker (the strongest finish/Fifty
    // asset) comes to hand, scoring is card-COUNT so holding it costs
    // nothing, and with multi-deck twins any opponent holding the other copy
    // can steal the swap first. The old "delay until a finish is visible"
    // posture lost the swap whenever the natural card got consumed by a meld
    // or discard in the meantime (playtest: three natural 8s were melded,
    // burning the 8♣ that could have reclaimed a table joker).
    return true;
  }

  @override
  bool shouldHoldCover(
    CpuObservation observation,
    CpuLegalAction cover, {
    EndgameKnown? endgame,
  }) {
    return coverHoldReasonFor(observation, cover, endgame: endgame) != null;
  }

  /// Why Expert would hold [cover] in hand instead of playing it, or null when
  /// the cover should be played. The boolean policy hook ([shouldHoldCover])
  /// delegates here; the coaching advisor reads the reason so it can NARRATE
  /// the hold the brain plays ("the drawn card fits that meld, but hold it
  /// because…") instead of going silent about a visibly coverable card.
  CoverHoldReason? coverHoldReasonFor(
    CpuObservation observation,
    CpuLegalAction cover, {
    EndgameKnown? endgame,
  }) {
    final cardIds = cover.descriptor.cardIds;
    if (cardIds.length != 1) {
      // Multi-card covers are not reasoned about here; preserve the prior
      // behaviour of always playing them.
      return null;
    }
    final card = handCardById(observation.ownHand, cardIds.single);
    if (card == null) {
      return null;
    }

    // A cover that leaves one card is a finish: that card goes out as the
    // final discard. Never hold a finish, for a Fifty or anything else — not
    // even to keep a joker (a seat holding a lone joker plus one card goes
    // out by laying the joker anywhere it fits and discarding the other).
    if (coverSetsUpFinish(observation.ownHand, cover)) {
      return null;
    }

    // Never burn a joker on a non-finishing cover. A held joker is the single
    // strongest finish/Fifty asset (it fits almost any incomplete meld later),
    // so playing it onto a cover is almost always a mistake — the playtest
    // "joker pushed onto a cover" bug.
    if (card.isJoker) {
      return CoverHoldReason.jokerGuard;
    }

    // Endgame Fifty hold: the weighed bet keeps this card in hand to wait for
    // a Fifty (as part of the Fifty shape, or as the chain starter that lets
    // the thrown card cover beside it).
    final choice = endgame != null
        ? endgame.choice
        : CpuMovePlanPipeline(this).endgameChoice(observation);
    if (choice != null && choice.holdsForFifty && choice.keeps(card.id)) {
      return CoverHoldReason.fiftyDevelopment;
    }

    // Existing posture: hold a cover that extends the seat's OWN run at an end,
    // to keep developing the run rather than burning the card early.
    final target = cover.descriptor.coverTarget;
    if (target == null || target.targetSeat != observation.seat) {
      return null;
    }
    final identity = card.effectiveIdentity;
    if (identity == null) {
      return null;
    }
    final ownMelds = observation.tableMeldsFor(observation.seat);
    if (target.meldIndex < 0 || target.meldIndex >= ownMelds.length) {
      return null;
    }
    final orders = _sequenceOrders(ownMelds[target.meldIndex]);
    if (orders == null) {
      return null;
    }
    // An ace covers EITHER end: it extends below a low-ace run (order 1, under
    // [orders.first]) or tops a King-high run (order 14, above orders.last ==
    // 13). [_sequenceOrders] reads the EXISTING run shape, so a King-high run
    // carries no order-14 yet; promote the ace cover to its high reading when
    // it sits above the King. Other ranks keep their single reading.
    final order = _rankOrder(identity.rank, highAce: orders.last == 13);
    return order == orders.first - 1 || order == orders.last + 1
        ? CoverHoldReason.ownRunExtension
        : null;
  }

  @override
  Comparator<CpuDiscardCandidate> discardComparator(
    CpuObservation observation,
  ) {
    final profile = OpponentThreatProfile.fromObservation(observation);
    // The shared table reading is a second, sharper defensive lens, not a
    // replacement for the profile above. The profile scans every opponent for
    // soft tells; the reading answers one exact question about the one seat
    // that actually receives this card next, decided by the real cover and
    // joker-replacement rules. Both run, and the profile's weights are
    // untouched.
    final reading = CpuTableReading.forObservation(observation);
    final hand = observation.ownHand;
    // Keep scores come from the shared disjoint best-grouping model
    // ([handKeepScores]): every card is scored by the value of the single meld /
    // group it lands in. A card committed to a meld scores that meld's value (so
    // it cannot inflate a loose neighbour — an A♥ locked in the aces set is not
    // borrowed as a heart-run partner for a loose 2♥/3♥), and a redundant
    // duplicate falls to a 0 solo. Because the grouping is disjoint this holds
    // for opened and unopened hands alike, replacing the old unopened-only
    // keep-partition exclusion with one root model.
    final keepScores = handKeepScores(hand);
    int keepScore(HareegCard card) => keepScores[card.id] ?? 0;

    return (left, right) {
      final leftCard = left.card;
      final rightCard = right.card;
      final leftDanger = profile.dangerScore(leftCard);
      final rightDanger = profile.dangerScore(rightCard);
      final dangerCompare = leftDanger.compareTo(rightDanger);
      if (dangerCompare != 0) {
        return dangerCompare;
      }

      // Next-seat feed risk: among cards the all-opponent profile rates the
      // same, keep the one the seat about to play would actually be handed a
      // gift by. This is the signal Skilled does not get.
      final feedCompare = boolAsc(
        reading.isFeedRisk(leftCard),
        reading.isFeedRisk(rightCard),
      );
      if (feedCompare != 0) {
        return feedCompare;
      }

      // Material signal: a group that can never complete is not worth the
      // keep score its shape earns it, so it is checked before that score.
      final starvedCompare = boolDesc(
        reading.isStarved(leftCard),
        reading.isStarved(rightCard),
      );
      if (starvedCompare != 0) {
        return starvedCompare;
      }

      // Potential-weighted: among equally (un)dangerous cards, shed the one
      // building the least. Keeps a developing high pair over a low complete
      // set and protects run/set anchors, instead of blindly dumping low pips.
      final keepCompare = keepScore(leftCard).compareTo(keepScore(rightCard));
      if (keepCompare != 0) {
        return keepCompare;
      }

      final leftTarget = profile.avoidFeedingScore(leftCard);
      final rightTarget = profile.avoidFeedingScore(rightCard);
      final targetCompare = leftTarget.compareTo(rightTarget);
      if (targetCompare != 0) {
        return targetCompare;
      }

      // Scoring counts cards, not pips, so pip value is only a stable last
      // tie-break. (It no longer flips under a Fifty hold: the endgame bet
      // ranks discards through this comparator, so reading the hold here
      // would loop.)
      return cardPipValue(leftCard).compareTo(cardPipValue(rightCard));
    };
  }

  @override
  bool allowAnyLegalMeldFallback(CpuObservation observation) => false;

  @override
  ClassicHareegCpuMovePlan fallback(CpuObservation observation) {
    return const SkilledCpuMovePlanner().plan(observation);
  }

  int _compareOpeningPartitions(
    CpuObservation observation,
    MeldPartition left,
    MeldPartition right,
  ) {
    if (observation.benchmarkOwner == null &&
        observation.stockCount >= ExpertCpuMovePlanner._freshStockCount) {
      final leftBand = _benchmarkBandScore(left.totalValue);
      final rightBand = _benchmarkBandScore(right.totalValue);
      final bandCompare = rightBand.compareTo(leftBand);
      if (bandCompare != 0) {
        return bandCompare;
      }

      final targetCompare =
          (left.totalValue - ExpertCpuMovePlanner._benchmarkTarget)
              .abs()
              .compareTo(
                (right.totalValue - ExpertCpuMovePlanner._benchmarkTarget)
                    .abs(),
              );
      if (targetCompare != 0) {
        return targetCompare;
      }

      final valueCompare = right.totalValue.compareTo(left.totalValue);
      if (valueCompare != 0) {
        return valueCompare;
      }
    }

    final requirement = observation.currentOpeningRequirement;
    final overCompare = (left.totalValue - requirement).compareTo(
      right.totalValue - requirement,
    );
    if (overCompare != 0) {
      return overCompare;
    }
    return _partitionKey(left).compareTo(_partitionKey(right));
  }

  int _benchmarkBandScore(int value) {
    if (value >= ExpertCpuMovePlanner._benchmarkFloor &&
        value <= ExpertCpuMovePlanner._benchmarkCeiling) {
      return 2;
    }
    if (value > ExpertCpuMovePlanner._benchmarkCeiling) {
      return 1;
    }
    return 0;
  }

  int _interiorJokerScore(MeldPartition partition) {
    var score = 0;
    for (final meld in partition.melds) {
      final orders = _sequenceOrders(meld);
      if (orders == null || orders.length < 3) {
        continue;
      }
      final minOrder = orders.reduce(
        (left, right) => left < right ? left : right,
      );
      final maxOrder = orders.reduce(
        (left, right) => left > right ? left : right,
      );
      for (final card in meld.cards) {
        if (!card.isJoker) {
          continue;
        }
        final identity = card.effectiveIdentity;
        if (identity == null) {
          continue;
        }
        final order = _rankOrder(identity.rank, highAce: maxOrder == 14);
        if (order > minOrder && order < maxOrder) {
          score += 1;
        }
      }
    }
    return score;
  }

  int _remainingPips(MeldPartition partition) {
    return handPipValue(partition.cardsRemaining);
  }

  String _partitionKey(MeldPartition partition) {
    final meldKeys =
        partition.melds
            .map(
              (meld) => meld.cards
                  .map(
                    (card) => '${card.id}:${card.effectiveIdentity?.key ?? ''}',
                  )
                  .join(','),
            )
            .toList()
          ..sort();
    return meldKeys.join('/');
  }
}

List<int>? _sequenceOrders(PlacedMeld meld) {
  final identities = meld.cards
      .map((card) => card.effectiveIdentity)
      .whereType<CardIdentity>()
      .toList(growable: false);
  if (identities.length != meld.cards.length || identities.length < 3) {
    return null;
  }
  final suit = identities.first.suit;
  if (identities.any((identity) => identity.suit != suit)) {
    return null;
  }

  final lowOrders = identities.map((identity) => identity.rank.order).toList()
    ..sort();
  if (_isConsecutive(lowOrders)) {
    return lowOrders;
  }

  final highOrders =
      identities
          .map((identity) => _rankOrder(identity.rank, highAce: true))
          .toList()
        ..sort();
  if (_isConsecutive(highOrders)) {
    return highOrders;
  }
  return null;
}

bool _isConsecutive(List<int> orders) {
  for (var index = 1; index < orders.length; index += 1) {
    if (orders[index] != orders[index - 1] + 1) {
      return false;
    }
  }
  return true;
}

int _rankOrder(CardRank rank, {required bool highAce}) {
  if (highAce && rank == CardRank.ace) {
    return 14;
  }
  return rank.order;
}
