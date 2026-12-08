import '../../domain/classic_hareeg/analysis/partial_hand_groups.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_action.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_fifty_claim_planner.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_finish_planner.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_round.dart';
import '../../domain/classic_hareeg/game/classic_hareeg_table_play_planner.dart';
import '../../domain/classic_hareeg/game/round_seed_algorithm.dart';
import '../../domain/classic_hareeg/models/playing_card.dart';
import '../../domain/classic_hareeg/rules/cover_rules.dart';
import '../../domain/classic_hareeg/rules/opening_rules.dart';
import 'cpu_difficulty_profile.dart';
import 'cpu_move_plan.dart';
import 'cpu_observation.dart';
import 'fifty_hold_bet.dart';

export '../../domain/classic_hareeg/analysis/partial_hand_groups.dart'
    show PartialGroupKind, PartialHandGroup, cardsCanMeldTogether;
export 'fifty_hold_bet.dart';

/// An endgame choice a caller already weighed: [choice] is
/// [CpuMovePlanPipeline.endgameChoice]'s answer, null included. A null
/// record means it has not been weighed.
typedef EndgameKnown = ({EndgameKeepOption? choice});

/// Legal action paired with its decoded descriptor.
///
/// The pipeline decodes legal action ids once and hands the resulting list to
/// every policy hook so tiers don't each re-run `ClassicHareegActionIds.describe`.
class CpuLegalAction {
  /// Creates a decoded legal action.
  const CpuLegalAction({required this.actionId, required this.descriptor});

  /// Legal action id from the rules engine.
  final String actionId;

  /// Decoded descriptor for [actionId].
  final ClassicHareegActionDescriptor descriptor;
}

/// Discard candidate considered by [CpuPlanPolicy.compareDiscards].
class CpuDiscardCandidate {
  /// Creates a discard candidate from a safe-discard action.
  const CpuDiscardCandidate({required this.action, required this.card});

  /// Legal action backing this candidate.
  final CpuLegalAction action;

  /// Card from the CPU hand that the action will discard.
  final HareegCard card;
}

/// Per-stage scoring policy supplied by a CPU tier to [CpuMovePlanPipeline].
///
/// The pipeline owns the plan spine — action decoding, branch ordering, the
/// partition / discard / cover walks — and asks the policy to fill in the
/// tier-specific scoring weights and posture for each stage.
abstract interface class CpuPlanPolicy {
  /// True when the CPU should attempt a Fifty claim with the current state.
  bool shouldClaimFifty(CpuObservation observation);

  /// Compares two playable partitions; lower wins (sorted ascending).
  int comparePartitions(
    CpuObservation observation,
    MeldPartition left,
    MeldPartition right,
  );

  /// Selects the cards to play from [partition] for the meld action id.
  ///
  /// Skilled and Expert differ on whether they preserve the full partition
  /// or peel a single meld for opened hands.
  List<HareegCard> selectMeldCards(
    CpuObservation observation,
    MeldPartition partition,
  );

  /// True when the CPU should take the top discard during the draw phase.
  bool shouldTakeDiscard(CpuObservation observation);

  /// How this tier weighs the endgame ([FiftyHoldBet]); null when it does not
  /// weigh it and just goes out when it can.
  EndgameBetProfile? endgameBetProfile(CpuObservation observation);

  /// True when the joker-replacement branch should fire for this observation.
  ///
  /// Skilled always replaces; Expert delays until a finish is visible.
  bool gateJokerReplacement(CpuObservation observation);

  /// True when the cover branch should pass over [cover] (e.g. when the cover
  /// is more valuable in hand than on the table). A hold keeps the card in
  /// hand, so the pipeline then passes over every cover that uses it.
  ///
  /// [endgame] is the plan's already weighed [endgameChoice], so a policy
  /// that reads it does not weigh the bet again for each cover.
  bool shouldHoldCover(
    CpuObservation observation,
    CpuLegalAction cover, {
    EndgameKnown? endgame,
  });

  /// Builds a comparator for safe-discard candidates.
  ///
  /// The policy is invoked once per plan, before the candidate sort, so it can
  /// hoist per-plan state (recent-pickup ranks, opponent threat profile, etc.)
  /// out of the comparator hot path. The returned comparator runs O(n log n)
  /// times during the sort and must be pure.
  Comparator<CpuDiscardCandidate> discardComparator(CpuObservation observation);

  /// True when, after [bestMeldAction] returns null but the policy is not
  /// holding for Fifty, the pipeline should grab the first legal meld of any
  /// kind as a meld-stage fallback.
  ///
  /// Skilled enables this (its priority fallback only reads legal action ids,
  /// so it can't run the same partition-ranking comparator and would otherwise
  /// miss obvious melds). Expert does not, because its Skilled fallback will
  /// re-run the partition ranker.
  bool allowAnyLegalMeldFallback(CpuObservation observation);

  /// Last-resort plan when no earlier branch chose a move.
  ClassicHareegCpuMovePlan fallback(CpuObservation observation);
}

/// Pipeline shared by every table-aware CPU tier.
///
/// Owns the structural spine — action decoding, the branch order, the partition
/// catalog, the discard threat walk, the Fifty posture, and the final plan
/// assembly. Tiers supply a [CpuPlanPolicy] that fills in the per-stage scoring.
class CpuMovePlanPipeline {
  /// Creates a pipeline bound to [policy].
  const CpuMovePlanPipeline(
    this.policy, {
    this.partitionLimit = defaultPartitionLimit,
  });

  /// Per-stage scoring policy for this tier.
  final CpuPlanPolicy policy;

  /// Upper bound for partition enumeration in [bestMeldAction].
  final int partitionLimit;

  /// Default upper bound for partition enumeration.
  static const int defaultPartitionLimit = 96;

  /// Runs the full plan pipeline for [observation].
  ClassicHareegCpuMovePlan plan(CpuObservation observation) {
    final actions = decodeLegalActions(observation);
    if (actions.isEmpty) {
      return const ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.noLegalActions,
        actionId: null,
      );
    }

    // Mid-proof on a claimed Fifty the rules engine serves the next step of
    // the validated finish plan as the single legal action. Take it verbatim:
    // a tier's own partition ranking could pick a different meld and break
    // the planned cover routing.
    if (observation.ownIsFiftyProofTurn) {
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.fiftyProof,
        actionId: actions.first.actionId,
      );
    }

    final fifty = firstActionOfKind(
      actions,
      ClassicHareegActionKind.claimFifty,
    );
    if (fifty != null && policy.shouldClaimFifty(observation)) {
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.fiftyClaim,
        actionId: fifty.actionId,
      );
    }

    if (observation.pendingDiscard != null) {
      final pendingMeld = bestMeldAction(observation);
      if (pendingMeld != null) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.meldPlay,
          actionId: pendingMeld,
        );
      }
      final pendingReturn = firstActionOfKind(
        actions,
        ClassicHareegActionKind.returnPendingDiscard,
      );
      if (pendingReturn != null) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.returnPendingDiscard,
          actionId: pendingReturn.actionId,
        );
      }
    }

    if (observation.turnPhase == TurnPhase.draw) {
      final takeDiscard = firstActionOfKind(
        actions,
        ClassicHareegActionKind.takeDiscard,
      );
      if (takeDiscard != null && policy.shouldTakeDiscard(observation)) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.takeDiscard,
          actionId: takeDiscard.actionId,
        );
      }
      final drawStock = firstActionOfKind(
        actions,
        ClassicHareegActionKind.drawStock,
      );
      if (drawStock != null) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.drawStock,
          actionId: drawStock.actionId,
        );
      }
    }

    // Joker replacement is checked BEFORE meld plays: the swap needs the
    // natural card still in hand, and the best meld may consume exactly that
    // card (e.g. three natural 8s whose 8♣ could first reclaim a table joker
    // representing it) — melding first destroys the swap forever, while
    // swapping first keeps the same meld playable with the freed joker.
    final replacement = firstActionOfKind(
      actions,
      ClassicHareegActionKind.replaceJoker,
    );
    if (replacement != null && policy.gateJokerReplacement(observation)) {
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.jokerReplacement,
        actionId: replacement.actionId,
      );
    }

    // Endgame: weigh every way to end the turn (go out, keep cards for a
    // Fifty, shed down) and play toward the chosen one. When the chosen shape
    // cannot be reached through the legal surface, fall through to the
    // general branches below.
    final endgame = endgameChoice(observation, actions);
    if (endgame != null) {
      final step = endgameStep(observation, actions, endgame);
      if (step != null) {
        return step;
      }
    }

    final meldAction = bestMeldAction(observation);
    if (meldAction != null) {
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.meldPlay,
        actionId: meldAction,
      );
    }
    if (policy.allowAnyLegalMeldFallback(observation)) {
      final legalMeld = _firstMeldAction(actions);
      if (legalMeld != null) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.meldPlay,
          actionId: legalMeld.actionId,
        );
      }
    }

    // Every cover is listed (each card on each meld it fits), and a hold is
    // about the card, not the meld: a card held for one target stays in hand
    // whatever else it fits. Settle the held cards first so the result does
    // not depend on which target the surface lists first.
    final covers = [
      for (final action in actions)
        if (action.descriptor.kind == ClassicHareegActionKind.placeCover)
          action,
    ];
    final knownEndgame = (choice: endgame);
    final heldCardIds = <String>{
      for (final action in covers)
        // A cover that leaves one card is a finish (the last card is the
        // final discard): no hold posture outranks going out.
        if (!coverSetsUpFinish(observation.ownHand, action) &&
            policy.shouldHoldCover(observation, action, endgame: knownEndgame))
          ...action.descriptor.cardIds,
    };
    for (final action in covers) {
      // A held card passes over only the covers that use it; another legal
      // cover (e.g. a freshly drawn lay-off) may still be the right play.
      if (!coverSetsUpFinish(observation.ownHand, action) &&
          action.descriptor.cardIds.any(heldCardIds.contains)) {
        continue;
      }
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.cover,
        actionId: action.actionId,
      );
    }

    final discard = bestDiscardAction(observation, actions);
    if (discard != null) {
      return ClassicHareegCpuMovePlan(
        scenario: ClassicHareegCpuMoveScenario.safeDiscard,
        actionId: discard.actionId,
      );
    }

    return policy.fallback(observation);
  }

  /// How this tier would end the turn in the endgame ([FiftyHoldBet]), with
  /// the tier's own discard ranking choosing the card thrown. Null when the
  /// tier does not weigh the endgame or the bet does not apply.
  EndgameKeepOption? endgameChoice(
    CpuObservation observation, [
    List<CpuLegalAction>? actions,
  ]) {
    final profile = policy.endgameBetProfile(observation);
    if (profile == null || !FiftyHoldBet.appliesTo(observation)) {
      return null;
    }
    return FiftyHoldBet.choose(
      observation,
      discardPreference: [
        for (final candidate in rankedDiscards(
          observation,
          actions ?? decodeLegalActions(observation),
        ))
          candidate.card.id,
      ],
      profile: profile,
    );
  }

  /// The next move toward [option]: a meld or cover laying only cards it
  /// plays, then its discard once nothing else is left to lay. Null when the
  /// legal surface offers no such move.
  ClassicHareegCpuMovePlan? endgameStep(
    CpuObservation observation,
    List<CpuLegalAction> actions,
    EndgameKeepOption option,
  ) {
    final handIds = {for (final card in observation.ownHand) card.id};
    final toPlay = {
      for (final card in option.played)
        if (handIds.contains(card.id)) card.id,
    };
    if (toPlay.isNotEmpty) {
      bool laysOnlyPlanned(CpuLegalAction action) {
        final ids = action.descriptor.cardIds;
        return ids.isNotEmpty && ids.every(toPlay.contains);
      }

      // A meld must keep the plan playable: the same cards can often be
      // grouped another way (7♣ 8♣ 9♣ instead of three sevens), which can
      // leave the rest of the plan nowhere to go. A planned meld always does;
      // another grouping (the tier's own joker identity, say) only when the
      // rest of the planned cards still go down after it.
      final plannedMelds = [
        for (final meld in option.melds)
          if (meld.cards.every((card) => handIds.contains(card.id))) meld,
      ];
      final plannedKeys = {
        for (final meld in plannedMelds) _idKey(meld.cards.map((c) => c.id)),
      };
      bool keepsPlanPlayable(ClassicHareegActionDescriptor descriptor) {
        if (option.melds.isEmpty) return true;
        final groups = descriptor.meldGroups ?? [descriptor.cardIds];
        if (groups.isNotEmpty &&
            groups.every((group) => plannedKeys.contains(_idKey(group)))) {
          return true;
        }
        return _planSurvivesMeld(observation, option, descriptor);
      }

      // The tier's own meld ranking first (its joker identity and partition
      // preferences), when that meld lays only planned cards.
      final ranked = bestMeldAction(observation);
      if (ranked != null) {
        final descriptor = ClassicHareegActionIds.describe(ranked);
        final ids = descriptor.cardIds;
        if (ids.isNotEmpty &&
            ids.every(toPlay.contains) &&
            keepsPlanPlayable(descriptor)) {
          return ClassicHareegCpuMovePlan(
            scenario: ClassicHareegCpuMoveScenario.meldPlay,
            actionId: ranked,
          );
        }
      }
      for (final action in actions) {
        if (action.descriptor.isMeldPlay &&
            laysOnlyPlanned(action) &&
            keepsPlanPlayable(action.descriptor)) {
          return ClassicHareegCpuMovePlan(
            scenario: ClassicHareegCpuMoveScenario.meldPlay,
            actionId: action.actionId,
          );
        }
      }
      if (plannedMelds.isNotEmpty) {
        // Nothing offered keeps the plan: lay a planned meld as planned,
        // jokers as the plan reads them.
        final meld = plannedMelds.first;
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.meldPlay,
          actionId: playMeldActionId(meld.cards, [
            for (final card in meld.cards)
              if (card.isJoker && card.representedIdentity != null)
                JokerMeldAssignment(
                  jokerId: card.id,
                  identity: card.representedIdentity!,
                ),
          ]),
        );
      }
      // A cover goes where the plan put it: the same card may fit another
      // meld, and only the planned one may leave the next card a place.
      // Its cards are the planned cover's next cards still in hand (a cover
      // already laid this turn has left the hand).
      bool followsPlannedCover(CpuLegalAction action) {
        final target = action.descriptor.coverTarget;
        final ids = action.descriptor.cardIds;
        if (target == null || ids.isEmpty) return false;
        for (final cover in option.covers) {
          if (cover.targetSeat != target.targetSeat ||
              cover.meldIndex != target.meldIndex) {
            continue;
          }
          final remaining = [
            for (final card in cover.cards)
              if (handIds.contains(card.id)) card.id,
          ];
          // The engine orders a multi-card cover itself, so compare the
          // planned next cards as a set.
          if (ids.length <= remaining.length &&
              ids.toSet().containsAll(remaining.take(ids.length))) {
            return true;
          }
        }
        return false;
      }

      for (final action in actions) {
        if (action.descriptor.kind == ClassicHareegActionKind.placeCover &&
            laysOnlyPlanned(action) &&
            (option.covers.isEmpty || followsPlannedCover(action))) {
          return ClassicHareegCpuMovePlan(
            scenario: ClassicHareegCpuMoveScenario.cover,
            actionId: action.actionId,
          );
        }
      }
      return null;
    }
    for (final action in actions) {
      if (action.descriptor.isDiscard &&
          action.descriptor.cardId == option.discard.id) {
        return ClassicHareegCpuMovePlan(
          scenario: ClassicHareegCpuMoveScenario.safeDiscard,
          actionId: action.actionId,
        );
      }
    }
    return null;
  }

  /// Whether [option]'s other planned cards still go down, ending on its
  /// discard, after the meld [descriptor] lays.
  static bool _planSurvivesMeld(
    CpuObservation observation,
    EndgameKeepOption option,
    ClassicHareegActionDescriptor descriptor,
  ) {
    final hand = observation.ownHand;
    final laid = descriptor.cardIds.toSet();
    final cards = [
      for (final id in descriptor.cardIds)
        ...hand.where((card) => card.id == id),
    ];
    final jokerIdentities = {
      for (final assignment
          in descriptor.jokerMeldChoice?.assignments ??
              const <JokerMeldAssignment>[])
        assignment.jokerId: assignment.identity,
    };
    final groups = descriptor.meldGroups;
    final resolved = groups == null || groups.length < 2
        ? ClassicHareegTablePlayPlanner.resolveTablePlay(
            cards,
            jokerIdentities: jokerIdentities.isEmpty ? null : jokerIdentities,
          )
        : ClassicHareegTablePlayPlanner.resolveGroupedTablePlay(
            [
              for (final group in groups)
                [
                  for (final id in group)
                    ...cards.where((card) => card.id == id),
                ],
            ],
            selectedCount: cards.length,
            jokerIdentities: jokerIdentities.isEmpty ? null : jokerIdentities,
          );
    if (!resolved.result.isValid) return false;
    final rest = [
      for (final card in option.played)
        if (!laid.contains(card.id) && hand.any((held) => held.id == card.id))
          card,
    ];
    if (rest.isEmpty) return true;
    // A held card a joker in the new meld stands in for can swap it back
    // (Q♥ joker-as-K♥ A♥ with the K♥ still in hand), freeing the joker to
    // go down instead.
    final newMelds = [for (final meld in resolved.melds) meld.cards.toList()];
    for (var index = 0; index < rest.length; index += 1) {
      final card = rest[index];
      final identity = card.identity;
      if (identity == null) continue;
      for (final meld in newMelds) {
        final slot = meld.indexWhere(
          (tableCard) =>
              tableCard.isJoker && tableCard.representedIdentity == identity,
        );
        if (slot == -1) continue;
        final joker = meld[slot];
        meld[slot] = card;
        rest[index] = HareegCard.joker(
          deckIndex: joker.deckIndex,
          jokerIndex: joker.jokerIndex ?? 0,
        );
        break;
      }
    }
    final table = {
      for (final entry in observation.tableMelds.entries)
        entry.key: [...entry.value],
    };
    table.putIfAbsent(observation.seat, () => []).addAll([
      for (final meld in newMelds) PlacedMeld.fromCards(meld),
    ]);
    return ClassicHareegFinishPlanner(
          [...rest, option.discard],
          coverTargets: ClassicHareegFinishCoverTarget.allFrom(table),
        ).planWithout(option.discard) !=
        null;
  }

  static String _idKey(Iterable<String> ids) =>
      (ids.toList()..sort()).join('|');

  /// Decodes legal action ids into structured [CpuLegalAction]s once per plan.
  static List<CpuLegalAction> decodeLegalActions(CpuObservation observation) {
    return [
      for (final id in observation.legalActionIds)
        CpuLegalAction(
          actionId: id,
          descriptor: ClassicHareegActionIds.describe(id),
        ),
    ];
  }

  /// Returns the first decoded action of [kind], or null when absent.
  static CpuLegalAction? firstActionOfKind(
    List<CpuLegalAction> actions,
    ClassicHareegActionKind kind,
  ) {
    for (final action in actions) {
      if (action.descriptor.kind == kind) {
        return action;
      }
    }
    return null;
  }

  static CpuLegalAction? _firstMeldAction(List<CpuLegalAction> actions) {
    for (final action in actions) {
      if (action.descriptor.isMeldPlay) {
        return action;
      }
    }
    return null;
  }

  /// Enumerates playable partitions ranked by [policy] and returns the meld
  /// action id for the chosen partition, or null when none is playable.
  String? bestMeldAction(CpuObservation observation) {
    if (observation.turnPhase != TurnPhase.action) {
      return null;
    }

    final pending = observation.pendingDiscard;
    final partitions = observation.partitions
        .enumerate(
          maxPartitions: partitionLimit,
          minMelds: 1,
          maxMelds: 5,
          mustUseCardId: pending?.id,
          minTotalValue: observation.ownHasOpened()
              ? null
              : observation.currentOpeningRequirement,
        )
        .where((partition) => _canPlayPartition(observation, partition))
        .toList();
    if (partitions.isEmpty) {
      return null;
    }

    partitions.sort(
      (left, right) => policy.comparePartitions(observation, left, right),
    );
    final partition = partitions.first;
    final cards = policy.selectMeldCards(observation, partition);
    if (cards.isEmpty || cards.length >= observation.ownHand.length) {
      return null;
    }
    return playMeldActionId(
      cards,
      partition.jokerAssignments,
      melds: plannedMeldsFor(cards, partition),
    );
  }

  /// The partition's melds that [cards] lay, in hand order, when the cards
  /// are exactly two or more of them and the engine would group them some
  /// other way; null otherwise.
  ///
  /// The rules engine reads a plain selection as one meld whenever it makes
  /// one, so a long run the partition split (6–9 and 10–K, four open ends
  /// instead of two) would go down whole unless the action names the split.
  /// A selection the engine already groups as planned keeps its plain id.
  static List<List<HareegCard>>? plannedMeldsFor(
    List<HareegCard> cards,
    MeldPartition partition,
  ) {
    final selected = {for (final card in cards) card.id};
    final melds = [
      for (final meld in partition.melds)
        if (meld.cards.every((card) => selected.contains(card.id)))
          [
            for (final card in cards)
              if (meld.cards.any((placed) => placed.id == card.id)) card,
          ],
    ];
    final covered = melds.fold<int>(0, (total, meld) => total + meld.length);
    if (melds.length < 2 || covered != selected.length) {
      return null;
    }
    final identities = {
      for (final assignment in partition.jokerAssignments)
        if (selected.contains(assignment.jokerId))
          assignment.jokerId: assignment.identity,
    };
    final engine = ClassicHareegTablePlayPlanner.resolveTablePlay(
      cards,
      jokerIdentities: identities.isEmpty ? null : identities,
    );
    if (engine.result.isValid && _sameGrouping(engine.melds, melds)) {
      return null;
    }
    return melds;
  }

  static bool _sameGrouping(
    List<PlacedMeld> engine,
    List<List<HareegCard>> planned,
  ) {
    String key(Iterable<HareegCard> cards) =>
        (cards.map((card) => card.id).toList()..sort()).join(',');
    final engineKeys = {for (final meld in engine) key(meld.cards)};
    return engine.length == planned.length &&
        planned.every((meld) => engineKeys.contains(key(meld)));
  }

  bool _canPlayPartition(CpuObservation observation, MeldPartition partition) {
    if (partition.cardsUsed.isEmpty || partition.cardsRemaining.isEmpty) {
      return false;
    }

    final pending = observation.pendingDiscard;
    if (pending != null && !partition.usesCardId(pending.id)) {
      return false;
    }

    if (!observation.ownHasOpened() &&
        partition.totalValue < observation.currentOpeningRequirement) {
      return false;
    }
    return true;
  }

  /// Builds the canonical play-meld action id for [cards] and [assignments].
  ///
  /// With [melds], the action names each meld so the engine lays them as
  /// planned.
  static String playMeldActionId(
    List<HareegCard> cards,
    List<JokerMeldAssignment> assignments, {
    List<List<HareegCard>>? melds,
  }) {
    final cardIds = cards.map((card) => card.id).toList(growable: false);
    final groups = melds == null
        ? null
        : [
            for (final meld in melds) [for (final card in meld) card.id],
          ];
    final selectedIds = cardIds.toSet();
    final selectedAssignments = [
      for (final assignment in assignments)
        if (selectedIds.contains(assignment.jokerId)) assignment,
    ];
    if (selectedAssignments.isEmpty) {
      return groups == null
          ? ClassicHareegActionIds.playMeldActionId(cardIds)
          : ClassicHareegActionIds.playMeldGroupsActionId(groups);
    }
    return ClassicHareegActionIds.playMeldWithJokerIdentitiesActionId(
      cardIds: cardIds,
      assignments: selectedAssignments,
      groups: groups,
    );
  }

  /// Filters [cards] to the CPU hand order (drops anything not in hand).
  static List<HareegCard> cardsInHandOrder(
    CpuObservation observation,
    Iterable<HareegCard> selected,
  ) {
    final selectedIds = selected.map((card) => card.id).toSet();
    return [
      for (final card in observation.ownHand)
        if (selectedIds.contains(card.id)) card,
    ];
  }

  /// Picks the highest-ranked safe-discard candidate using [policy].
  CpuLegalAction? bestDiscardAction(
    CpuObservation observation,
    List<CpuLegalAction> actions,
  ) {
    final ranked = rankedDiscards(observation, actions);
    return ranked.isEmpty ? null : ranked.first.action;
  }

  /// Every legal safe discard, ranked best first by the policy's comparator.
  List<CpuDiscardCandidate> rankedDiscards(
    CpuObservation observation,
    List<CpuLegalAction> actions,
  ) {
    final candidates = <CpuDiscardCandidate>[];
    for (final action in actions) {
      if (!action.descriptor.isSafeDiscard) {
        continue;
      }
      final cardId = action.descriptor.cardId;
      final card = cardId == null
          ? null
          : handCardById(observation.ownHand, cardId);
      if (card == null) {
        continue;
      }
      candidates.add(CpuDiscardCandidate(action: action, card: card));
    }
    if (candidates.isEmpty) {
      return candidates;
    }

    final comparator = policy.discardComparator(observation);
    candidates.sort((left, right) {
      final compare = comparator(left, right);
      if (compare != 0) {
        return compare;
      }
      return left.action.actionId.compareTo(right.action.actionId);
    });
    return candidates;
  }
}

/// The card in [hand] with id [cardId], or null when it is not held.
HareegCard? handCardById(List<HareegCard> hand, String cardId) {
  for (final card in hand) {
    if (card.id == cardId) {
      return card;
    }
  }
  return null;
}

/// Whether playing [cover] leaves at most one card in [hand], so the turn can
/// end on that card as the final discard: a finish, not a lay-off.
bool coverSetsUpFinish(List<HareegCard> hand, CpuLegalAction cover) {
  return hand.length - cover.descriptor.cardIds.length <= 1;
}

/// True when the CPU seat owns the Fifty claim window and actually has a
/// finishing plan — i.e. the claim would land on the success branch
/// instead of the wrong-claim mistake branch.
///
/// Shared across every tier: the rules engine advertises claim-fifty for any
/// open window so humans can attempt wrong claims, and the CPU should never
/// take that branch. Cover-aware: a finish that routes through covers of
/// existing table melds counts.
bool canSuccessfullyClaimFiftyFor(CpuObservation observation) {
  if (!observation.ownIsFiftyClaimant) return false;
  final discarded = observation.topDiscard;
  if (discarded != null) {
    return ClassicHareegFiftyClaimPlanner.finishPlanForClaim(
          hand: observation.ownHand,
          discarded: discarded,
          playerOpened: observation.ownHasOpened(),
          coverTargets: ClassicHareegFinishCoverTarget.allFrom(
            observation.tableMelds,
          ),
          openingRequirement: observation.currentOpeningRequirement,
        ) !=
        null;
  }
  return observation.finishingPartition() != null;
}

/// True when the CPU should actually take a valid Fifty claim.
///
/// Validity and miss chance are intentionally separated: the rules engine still
/// decides whether a claim can finish, while the difficulty profile controls
/// whether this CPU notices the opportunity in time.
bool shouldAttemptFiftyClaimFor(
  CpuObservation observation, {
  CpuDifficultyProfile? profile,
}) {
  if (!canSuccessfullyClaimFiftyFor(observation)) {
    return false;
  }
  return !shouldMissFiftyClaimFor(observation, profile: profile);
}

/// Deterministic miss check for a valid Fifty opportunity.
///
/// The bucket is derived from visible, stable decision facts instead of random
/// process state, so replayed seeds and tests stay reproducible while the
/// difficulty profile still creates a miss distribution over many positions.
bool shouldMissFiftyClaimFor(
  CpuObservation observation, {
  CpuDifficultyProfile? profile,
}) {
  final activeProfile = profile ?? observation.difficultyProfile;
  final missChance = activeProfile.fiftyMissChance;
  if (missChance <= 0) {
    return false;
  }
  if (missChance >= 1) {
    return true;
  }

  final bucket = _stableFiftyDecisionBucket(observation);
  final threshold = (missChance * 10000).round();
  return bucket < threshold;
}

int _stableFiftyDecisionBucket(CpuObservation observation) {
  final handIds = observation.ownHand.map((card) => card.id).toList()..sort();
  final parts = [
    observation.difficulty.name,
    observation.seat.name,
    observation.topDiscard?.id ?? '-',
    observation.topDiscard?.effectiveIdentity?.key ?? '-',
    '${observation.stockCount}',
    '${observation.discardCount}',
    '${observation.currentOpeningRequirement}',
    handIds.join(','),
  ];
  return stableBucket(parts.join('|'), modulo: 10000);
}

/// FNV-1a hash of [value] reduced to `0..modulo-1`, identical on every
/// runtime. Public for tests.
int stableBucket(String value, {required int modulo}) {
  var hash = 0x811c9dc5;
  for (final codeUnit in value.codeUnits) {
    hash ^= codeUnit;
    // Split multiply: a plain `hash * 0x01000193` passes 2^53 on compiled
    // JavaScript and loses low bits, so web CPUs would bucket differently.
    hash = fnvMultiply32(hash);
  }
  return hash % modulo;
}

/// Pure predicate: should the CPU take the top discard during the draw phase?
///
/// Used by every tier as a shared baseline; Expert adds a thin-stock fallback
/// on top of this result.
///
/// [searchCap] must be the partition limit the tier's meld planner uses after
/// the take ([CpuMovePlanPipeline.partitionLimit]). The search after the take
/// covers the same hand with the same filters, so it then finds every meld
/// this one found and the seat never takes a card it cannot lay. Too small a
/// cap misses openings a raised requirement leaves rare: at 70 the only
/// qualifying partition can sit dozens of nodes deep.
bool shouldTakeDiscardForObservationCore(
  CpuObservation observation, {
  int searchCap = CpuMovePlanPipeline.defaultPartitionLimit,
}) {
  final discarded = observation.topDiscard;
  if (discarded == null) {
    return false;
  }
  final cards = [...observation.ownHand, discarded];
  final openingFloor = observation.ownHasOpened()
      ? null
      : observation.currentOpeningRequirement;
  final partitions = MeldPartitionEnumerator.partitionsOf(
    cards,
    mustUseCardId: discarded.id,
    minTotalValue: openingFloor,
    safetyCap: searchCap,
  );
  for (final partition in partitions) {
    // A taken discard must be used this turn, and the turn ends on a discard.
    // A partition that melds the whole hand away (hand + pickup form the
    // melds exactly, at any hand size) leaves nothing to throw, so the engine
    // can only take the card back: the seat would pick up, return it, and
    // draw — every time that card comes round. Never worth taking.
    if (partition.cardsRemaining.isEmpty) {
      continue;
    }
    if (partition.cardsRemaining.length < observation.ownHand.length ||
        _extendsSetToFour(discarded, partition)) {
      return true;
    }
  }
  return false;
}

/// Whether an opened seat could keep the top discard by playing it onto the
/// table this turn, and still end the turn on a discard.
///
/// Mirrors the engine's pending-discard surface for opened seats
/// (`ClassicHareegTablePlayPlanner.coverActionIds` /
/// `replaceJokerActionIds` with the taken card as `mustUseCardId`): a cover
/// of one to three cards that includes the taken card, onto any seat's meld,
/// that does not empty the hand; or swapping the taken card for a table joker
/// standing in for it. This is the only other way a taken discard can be
/// kept (melding it is [shouldTakeDiscardForObservationCore]'s case); pickups
/// that pass neither are taken back by the engine, so a planner must not
/// make them.
bool canCoverWithTakenDiscard(CpuObservation observation) {
  final discarded = observation.topDiscard;
  final hand = observation.ownHand;
  if (discarded == null || !observation.ownHasOpened() || hand.isEmpty) {
    return false;
  }
  final tableMelds = [
    for (final melds in observation.tableMelds.values)
      for (final meld in melds) meld.cards,
  ];

  // Swap the taken card for a joker that represents it.
  final identity = discarded.effectiveIdentity;
  if (!discarded.isJoker && identity != null) {
    for (final meld in tableMelds) {
      for (final card in meld) {
        if (card.isJoker && card.representedIdentity == identity) {
          return true;
        }
      }
    }
  }

  // Cover groups: the taken card plus up to two hand cards, leaving at least
  // one card in hand to discard (the hand after the take is hand + 1).
  final groups = <List<HareegCard>>[
    [discarded],
    for (var i = 0; i < hand.length; i++) ...[
      [discarded, hand[i]],
      for (var j = i + 1; j < hand.length; j++) [discarded, hand[i], hand[j]],
    ],
  ];
  for (final group in groups) {
    if (hand.length + 1 - group.length < 1) continue;
    for (final meld in tableMelds) {
      if (ClassicHareegCoverRules.orderedCoverCards(
            tableMeld: meld,
            candidates: group,
          ) !=
          null) {
        return true;
      }
    }
  }
  return false;
}

bool _extendsSetToFour(HareegCard discarded, MeldPartition partition) {
  final identity = discarded.effectiveIdentity;
  if (identity == null) {
    return false;
  }
  for (final meld in partition.melds) {
    final identities = meld.cards
        .map((card) => card.effectiveIdentity)
        .whereType<CardIdentity>()
        .toList(growable: false);
    if (identities.length == 4 &&
        identities.every((candidate) => candidate.rank == identity.rank)) {
      return true;
    }
  }
  return false;
}

/// Pip value used by every tier's hand / partition scoring.
int cardPipValue(HareegCard card) {
  return card.effectiveIdentity?.rank.value ?? 25;
}

/// Per-card "keep score" for every card in [hand]: the value of the meld/group
/// the card belongs to in the hand's best DISJOINT grouping. Higher means more
/// worth keeping; the discard logic sheds the lowest-scoring legal card.
///
/// The grouping is built once — the best complete-meld partition (via the
/// battle-tested [MeldPartitionEnumerator], which handles jokers and ace
/// high/low) plus a max-value pair / two-run matching over the leftover cards —
/// and then each card is scored by the value of the single group it lands in.
/// Because the grouping is DISJOINT (every card belongs to exactly one group),
/// no card can claim a run/set partner that another card already used. That is
/// the whole point: it kills the double-counting the old per-card neighbour sum
/// suffered from. Concretely:
///
/// - A card committed to a complete meld scores that meld's full value, so all
///   members of a meld outrank loose cards (a run anchor is protected) — but a
///   redundant duplicate cannot borrow the meld's value, because the distinct
///   members already fill the meld and the duplicate falls to a solo group.
/// - A developing PAIR / two-run scores its group value (`value × 2` for a pair,
///   the pip sum for a two-run), so a high developing pair can outrank a low
///   COMPLETE set — matching the owner's "keep the 8s, shed the low 3-set" call.
/// - A SOLO card scores its own pip (its ceiling — a lone King beats a loose low
///   pair), UNLESS it has a rank-AND-suit twin elsewhere (a true duplicate),
///   in which case it scores 0 and is shed first.
/// - A joker is never deadwood and scores very high.
///
/// This is the single root model shared by the Expert discard comparator and the
/// coach; it subsumes the earlier hand-by-hand patches (committed-meld inflation,
/// redundant duplicates, run/set-anchor protection) under one disjoint grouping.
Map<String, int> handKeepScores(List<HareegCard> hand) {
  final scores = <String, int>{};
  // One derivation of the leftover set, shared with development liveness, so
  // the two can never disagree about which cards are still developing.
  final split = splitForPartialGroups(hand);
  final partition = split.partition;
  if (partition != null) {
    for (final meld in partition.melds) {
      final value = meld.valueSnapshot;
      for (final card in meld.cards) {
        scores[card.id] = value;
      }
    }
  }

  // One grouping algorithm in the repository: the shared selector owns the
  // pair/two-run/solo choice, and the keep score is just each group's value
  // applied to its members.
  final groups = selectPartialGroups(
    cards: split.leftovers,
    hand: hand,
    soloValue: _soloScore,
  );
  for (final group in groups) {
    for (final card in group.cards) {
      scores[card.id] = group.value;
    }
  }

  for (final card in hand) {
    scores.putIfAbsent(card.id, () => _soloScore(card, hand));
  }
  return scores;
}

/// Solo-group value for [card]: its pip ceiling, or 0 when [hand] holds a true
/// duplicate (another card of the same rank AND suit) — a redundant copy whose
/// rank potential is already carried by its twin, so it is shed first.
///
/// Public because the shared grouping in `lib/domain/` takes the solo value as
/// a function argument: the analysis layer must not import `lib/cpu`, so the
/// one scoring model is passed in rather than reached for.
int partialSoloValue(HareegCard card, List<HareegCard> hand) {
  return _soloScore(card, hand);
}

int _soloScore(HareegCard card, List<HareegCard> hand) {
  if (card.isJoker) {
    return 1 << 20;
  }
  final identity = card.effectiveIdentity;
  if (identity == null) {
    return 1 << 20;
  }
  for (final other in hand) {
    if (other.id == card.id) {
      continue;
    }
    final otherIdentity = other.effectiveIdentity;
    if (otherIdentity != null &&
        otherIdentity.rank == identity.rank &&
        otherIdentity.suit == identity.suit) {
      return 0;
    }
  }
  return identity.rank.value;
}

/// Sum of [cardPipValue] across [cards].
int handPipValue(Iterable<HareegCard> cards) {
  return cards.fold<int>(0, (total, card) => total + cardPipValue(card));
}

/// Stable descending boolean compare: true sorts before false.
int boolDesc(bool left, bool right) {
  if (left == right) {
    return 0;
  }
  return left ? -1 : 1;
}

/// Stable ascending boolean compare: false sorts before true.
int boolAsc(bool left, bool right) {
  if (left == right) {
    return 0;
  }
  return left ? 1 : -1;
}
