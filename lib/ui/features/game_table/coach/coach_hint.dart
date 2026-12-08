import 'package:material_ui/material_ui.dart';

import '../../../../cpu/classic_hareeg/coaching/coaching_insight.dart';
import '../../../../domain/classic_hareeg/models/playing_card.dart';
import '../../../../l10n/app_strings.dart';

/// Resolves a physical card id to its effective identity for hint copy.
///
/// Returns null when the id is unknown or the card has no resolved identity
/// (e.g. an unassigned joker); the presenter falls back to a generic noun.
typedef CoachIdentityLookup = CardIdentity? Function(String cardId);

/// Which zone of the table a hint is anchored to. The callout sits in the
/// zone; the coach ring on [CoachHint.ringCardIds] does the precise pointing.
enum CoachZone {
  /// The human hand (bottom of the table).
  hand,

  /// The central discard pile.
  discard,
}

/// How loudly a hint presents.
enum CoachIntensity {
  /// Persistent, low-key guidance with a dismiss affordance.
  quiet,

  /// An urgent moment (finish / Fifty) that scales in to centre stage.
  popIn,
}

/// Accent palette a callout uses. Teal is the default coach colour; finish is
/// the ember accent; Fifty is the reserved Fifty heat.
enum CoachAccent { coach, finish, fifty }

/// A fully localized, presentation-ready coaching hint derived from one
/// [CoachingInsight]. The engine emits structured insights with no strings;
/// [CoachHintPresenter] turns the top insight into this UI model.
@immutable
class CoachHint {
  /// Creates a coach hint.
  const CoachHint({
    required this.category,
    required this.title,
    required this.body,
    required this.icon,
    required this.zone,
    required this.intensity,
    required this.accent,
    required this.ringCardIds,
    required this.situationKey,
    this.ringGroups = const [],
    this.discardRingCardIds = const [],
  });

  /// Source insight category (drives icon/zone/intensity and tests).
  final CoachingInsightCategory category;

  /// Short eyebrow-style headline.
  final String title;

  /// One-line explanation.
  final String body;

  /// Leading icon.
  final IconData icon;

  /// Zone the callout anchors to.
  final CoachZone zone;

  /// Presentation intensity.
  final CoachIntensity intensity;

  /// Accent palette for the callout.
  final CoachAccent accent;

  /// Card ids the table should ring with the coach highlight. May be empty
  /// (e.g. the Fifty insight, where the flame Fifty cue already marks the
  /// discard, so a second teal ring would clash).
  final List<String> ringCardIds;

  /// Stable identity for this hint's *situation*. The coach overlay keys its
  /// entrance animation on this so the callout re-animates only when the
  /// situation actually changes (and stays put while the same hint persists).
  /// Derived from the category plus the insight's highlight ids (not
  /// [ringCardIds], so the Fifty hint still has a stable key even though it
  /// rings nothing).
  final String situationKey;

  /// Hand-card ids grouped by the meld they form, so the table can ring each
  /// meld in a distinct coach hue. Empty when the hint has no meld grouping.
  final List<List<String>> ringGroups;

  /// Card ids the table should ring in the warm "let this go" discard hue,
  /// distinct from the cool keep rings. Used when a hint both shows what to keep
  /// and recommends a specific card to discard. Empty when there is none.
  final List<String> discardRingCardIds;
}

/// Maps a structured [CoachingInsight] to a localized [CoachHint].
abstract final class CoachHintPresenter {
  /// Builds a presentation hint for [insight], or null when it cannot be
  /// rendered. [topDiscardIdentity] is the effective identity of the current
  /// top discard, used by the Fifty and pickup hints.
  static CoachHint? present({
    required CoachingInsight insight,
    required AppStrings strings,
    required CoachIdentityLookup identityForCardId,
    required CardIdentity? topDiscardIdentity,
  }) {
    final key = _situationKey(insight);
    switch (insight.category) {
      case CoachingInsightCategory.finishAvailable:
        // A full finish plan carries its final discard: walk the player
        // through it explicitly — lay the ringed groups, then throw the named
        // card (warm ring). A finish-by-cover with no discard (covering the
        // last cards empties the hand) keeps its own body; the bare trivial
        // finish keeps the generic copy. An unopened seat learns the bypass.
        final finishDiscardId = insight.discardCardId;
        String finishBody;
        if (finishDiscardId != null) {
          finishBody = strings.coachFinishPlanBody(
            identityForCardId(finishDiscardId),
          );
        } else if (insight.coverFinishes) {
          finishBody = strings.coachCoverFinishBody;
        } else {
          finishBody = strings.coachFinishBody;
        }
        // The bypass teaching rides on EVERY finish variant: today the
        // advisor only flags it alongside a named final discard, but the
        // copy must not silently depend on that pairing.
        if (insight.bypassesOpening) {
          finishBody = '$finishBody ${strings.coachFinishOpensSuffix}';
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachFinishTitle,
          body: finishBody,
          icon: Icons.emoji_events_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.popIn,
          accent: CoachAccent.finish,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          discardRingCardIds: [?finishDiscardId],
          situationKey: key,
        );
      case CoachingInsightCategory.fiftyAvailable:
        return CoachHint(
          category: insight.category,
          title: strings.coachFiftyTitle,
          body: strings.coachFiftyBody(topDiscardIdentity),
          icon: Icons.local_fire_department,
          zone: CoachZone.discard,
          intensity: CoachIntensity.popIn,
          accent: CoachAccent.fifty,
          // The flame Fifty cue already rings the discard; leave it to that.
          ringCardIds: const [],
          situationKey: key,
        );
      case CoachingInsightCategory.openNow:
        return CoachHint(
          category: insight.category,
          title: strings.coachOpenNowTitle,
          body: strings.coachOpenNowBody,
          icon: Icons.lock_open_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          situationKey: key,
        );
      case CoachingInsightCategory.openingProgress:
        final requirement = insight.openingRequirement ?? 0;
        final best = insight.openingBestValue ?? 0;
        final shortfall = insight.openingShortfall ?? requirement;
        final progress = best <= 0
            ? strings.coachOpeningProgressNoMeldBody(requirement)
            : strings.coachOpeningProgressBody(
                requirement: requirement,
                best: best,
                shortfall: shortfall,
              );
        // Combine the keep guidance with the discard so a single hint says both
        // "build toward N (keep these)" and "throw this one" — the keep cards
        // ring teal/grouped, the discard card rings the warm discard hue. A
        // hold-back warning (the obvious throw is dangerous) rides along too.
        final openDiscardId = insight.discardCardId;
        var body = openDiscardId == null
            ? progress
            : '$progress ${strings.coachDiscardToBuildSuffix(identityForCardId(openDiscardId))}';
        final openAvoid = _avoidSuffix(insight, strings, identityForCardId);
        if (openAvoid != null) {
          body = '$body $openAvoid';
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachOpeningProgressTitle,
          body: body,
          icon: Icons.trending_up,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          // The hold-back card rings in the cool keep hue: the message is
          // "this one stays in your hand for now".
          ringCardIds: [
            ...insight.highlightCardIds,
            if (insight.avoidCardId != null) insight.avoidCardId!,
          ],
          ringGroups: insight.meldGroups,
          discardRingCardIds: [?openDiscardId],
          situationKey: key,
        );
      case CoachingInsightCategory.playMeld:
        // Combine an available lay-off cover into the same hint (its card + meld
        // ring as a second group via meldGroups), so "play this meld" and "lay
        // off that card" surface together instead of the meld alone.
        final meldCoverId = insight.coverCardId;
        final meldBody = meldCoverId == null
            ? strings.coachPlayMeldBody
            : '${strings.coachPlayMeldBody} '
                  '${strings.coachPlayMeldAlsoCoverSuffix(identityForCardId(meldCoverId))}';
        return CoachHint(
          category: insight.category,
          title: strings.coachPlayMeldTitle,
          body: meldBody,
          icon: Icons.style_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          situationKey: key,
        );
      case CoachingInsightCategory.pickupCompletesMeld:
        return CoachHint(
          category: insight.category,
          title: strings.coachPickupTitle,
          body: strings.coachPickupBody(topDiscardIdentity),
          icon: Icons.download_outlined,
          zone: CoachZone.discard,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          situationKey: key,
        );
      case CoachingInsightCategory.playCover:
        final cardId = insight.coverCardId;
        return CoachHint(
          category: insight.category,
          title: strings.coachPlayCoverTitle,
          // When several independent covers exist, frame it as a choice; the
          // rings (grouped via meldGroups) show each option.
          body: insight.coverIsChoice
              ? strings.coachCoverChoiceBody
              : strings.coachPlayCoverBody(
                  cardId == null ? null : identityForCardId(cardId),
                ),
          icon: Icons.playlist_add,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          situationKey: key,
        );
      case CoachingInsightCategory.jokerAdvice:
        final cardId = insight.jokerCardId;
        var jokerBody = strings.coachJokerBody(
          cardId == null ? null : identityForCardId(cardId),
        );
        // The swap card also anchors a playable meld (carried as a ring
        // group): teach the order — swap first, the meld still works with
        // the freed joker, so melding first would burn the swap.
        if (insight.meldGroups.isNotEmpty) {
          jokerBody = '$jokerBody ${strings.coachJokerSwapMeldSuffix}';
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachJokerTitle,
          body: jokerBody,
          icon: Icons.swap_horiz,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          situationKey: key,
        );
      case CoachingInsightCategory.discardSuggestion:
        final cardId = insight.discardCardId;
        var discardBody = strings.coachDiscardBody(
          cardId == null ? null : identityForCardId(cardId),
        );
        final discardAvoid = _avoidSuffix(insight, strings, identityForCardId);
        if (discardAvoid != null) {
          discardBody = '$discardBody $discardAvoid';
        }
        // Narrated cover hold: the brain sees the legal lay-off and is
        // deliberately keeping it — say so, the moment the card exists
        // (silence about a freshly drawn cover reads as coach blindness).
        final holdReason = insight.holdCoverReason;
        final holdCoverId = insight.coverCardId;
        if (holdReason != null && holdCoverId != null) {
          final holdLine = switch (holdReason) {
            CoachCoverHoldReason.jokerGuard =>
              strings.coachHoldCoverJokerSuffix,
            CoachCoverHoldReason.fiftyDevelopment =>
              strings.coachHoldCoverFiftySuffix(identityForCardId(holdCoverId)),
            CoachCoverHoldReason.ownRunExtension =>
              strings.coachHoldCoverOwnRunSuffix(
                identityForCardId(holdCoverId),
              ),
          };
          discardBody = '$discardBody $holdLine';
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachDiscardTitle,
          body: discardBody,
          icon: Icons.upload_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          // "Discard this" rings in the warm discard hue, not the teal keep
          // hue; the hold-back card and the held cover (with its target meld,
          // grouped) ring cool — they stay in hand / on the table.
          ringCardIds: [
            ?insight.avoidCardId,
            for (final group in insight.meldGroups) ...group,
          ],
          ringGroups: insight.meldGroups,
          discardRingCardIds: [?cardId],
          situationKey: key,
        );
      case CoachingInsightCategory.takeAndFinish:
        return CoachHint(
          category: insight.category,
          title: strings.coachTakeAndFinishTitle,
          body: strings.coachTakeAndFinishBody(topDiscardIdentity),
          icon: Icons.emoji_events_outlined,
          zone: CoachZone.discard,
          intensity: CoachIntensity.popIn,
          accent: CoachAccent.finish,
          ringCardIds: insight.highlightCardIds,
          situationKey: key,
        );
      case CoachingInsightCategory.fiftyHold:
        if (!insight.subjectIsSelf && insight.subjectSeat == null) {
          // The target variant names the punished seat: without it the copy
          // cannot be built. The advisor always pairs the two by construction;
          // assert that in debug, and skip the hint in release rather than
          // crashing on a force-unwrap.
          assert(false, 'fiftyHold target requires subjectSeat');
          return null;
        }
        var holdBody = insight.subjectIsSelf
            ? strings.coachFiftyHoldSelfBody(insight.subjectValue ?? 0)
            : strings.coachFiftyHoldTargetBody(
                opponent: insight.subjectSeat!,
                score: insight.subjectValue ?? 0,
              );
        final fiftyPercent = insight.fiftyChancePercent;
        final caughtPercent = insight.caughtChancePercent;
        final cardsKept = insight.cardsKept;
        if (fiftyPercent != null &&
            caughtPercent != null &&
            cardsKept != null) {
          holdBody =
              '$holdBody ${strings.coachFiftyHoldOdds(fiftyPercent: fiftyPercent, caughtPercent: caughtPercent, cardsKept: cardsKept)}';
        }
        // The throw that keeps the hold alive: without it the hint says
        // "hold" but leaves the player guessing how to end the turn (and the
        // guess can be illegal — a finish's final discard may be cover-blocked
        // as a plain throw).
        final holdDiscardId = insight.discardCardId;
        if (holdDiscardId != null) {
          holdBody =
              '$holdBody ${strings.coachFiftyHoldDiscardSuffix(identityForCardId(holdDiscardId), layFirst: [for (final id in insight.playFirstCardIds) identityForCardId(id)])}';
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachFiftyHoldTitle,
          body: holdBody,
          icon: Icons.local_fire_department,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.fifty,
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          discardRingCardIds: [?holdDiscardId],
          situationKey: key,
        );
      case CoachingInsightCategory.scorePosture:
        if (!insight.subjectIsSelf && insight.subjectSeat == null) {
          // The target variant names the pressed opponent; the self variant
          // does not need a seat. Skip the banner in release if the target
          // seat is somehow absent rather than force-unwrapping into a crash.
          assert(false, 'scorePosture target requires subjectSeat');
          return null;
        }
        return CoachHint(
          category: insight.category,
          title: insight.subjectIsSelf
              ? strings.coachScoreSelfTitle
              : strings.coachScoreTargetTitle,
          body: insight.subjectIsSelf
              ? strings.coachScoreSelfBody(
                  score: insight.subjectValue ?? 0,
                  threshold: insight.subjectThreshold ?? 31,
                )
              : strings.coachScoreTargetBody(
                  opponent: insight.subjectSeat!,
                  score: insight.subjectValue ?? 0,
                ),
          icon: Icons.leaderboard_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: const [],
          situationKey: key,
        );
      case CoachingInsightCategory.endgameStockLow:
        return CoachHint(
          category: insight.category,
          title: strings.coachStockLowTitle,
          body: strings.coachStockLowBody(insight.subjectValue ?? 0),
          icon: Icons.hourglass_bottom,
          zone: CoachZone.discard,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: const [],
          situationKey: key,
        );
      case CoachingInsightCategory.opponentCloseToFinish:
        if (insight.subjectSeat == null) {
          // Names the near-finished opponent; the banner is meaningless
          // without it. Assert in debug, skip in release.
          assert(false, 'opponentCloseToFinish requires subjectSeat');
          return null;
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachOpponentCloseTitle,
          body: strings.coachOpponentCloseBody(
            opponent: insight.subjectSeat!,
            count: insight.subjectValue ?? 0,
          ),
          icon: Icons.timer_outlined,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: const [],
          situationKey: key,
        );
      case CoachingInsightCategory.benchmarkAlert:
        if (insight.subjectSeat == null) {
          // Names the benchmark owner; the copy cannot be built without it.
          // Assert in debug, skip in release.
          assert(false, 'benchmarkAlert requires subjectSeat');
          return null;
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachBenchmarkTitle,
          body: strings.coachBenchmarkBody(
            owner: insight.subjectSeat!,
            requirement: insight.openingRequirement ?? 0,
          ),
          icon: Icons.vertical_align_top,
          zone: CoachZone.hand,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: const [],
          situationKey: key,
        );
      case CoachingInsightCategory.baitDiscard:
        return CoachHint(
          category: insight.category,
          title: strings.coachBaitTitle,
          body: strings.coachBaitBody(topDiscardIdentity),
          icon: Icons.visibility_off_outlined,
          zone: CoachZone.discard,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          ringCardIds: insight.highlightCardIds,
          situationKey: key,
        );
      case CoachingInsightCategory.drawStock:
        // An unopened seat carries its opening progress here (folded in by the
        // advisor) so the draw hint shows the shortfall instead of dropping it.
        final drawBest = insight.openingBestValue;
        final drawShortfall = insight.openingShortfall;
        final String drawBody;
        if (drawBest != null && drawBest > 0 && drawShortfall != null) {
          // Shortfall 0 = the hand already meets the opening value; the draw
          // still comes first, so frame opening as the next step.
          drawBody = drawShortfall <= 0
              ? strings.coachDrawBodyCanOpen
              : strings.coachDrawBodyWithProgress(
                  best: drawBest,
                  shortfall: drawShortfall,
                );
        } else {
          drawBody = strings.coachDrawBody;
        }
        return CoachHint(
          category: insight.category,
          title: strings.coachDrawTitle,
          body: drawBody,
          icon: Icons.layers_outlined,
          zone: CoachZone.discard,
          intensity: CoachIntensity.quiet,
          accent: CoachAccent.coach,
          // Ring the in-hand cards that make up the best meld-in-progress (the
          // stock is highlighted separately via the drawStock category) so an
          // unopened seat still sees which cards feed its opening value.
          ringCardIds: insight.highlightCardIds,
          ringGroups: insight.meldGroups,
          situationKey: key,
        );
    }
  }

  // The hold-back warning line riding on a discard-carrying hint, or null
  // when the insight carries none.
  static String? _avoidSuffix(
    CoachingInsight insight,
    AppStrings strings,
    CoachIdentityLookup identityForCardId,
  ) {
    final avoidId = insight.avoidCardId;
    final opponent = insight.avoidOpponent;
    if (avoidId == null || opponent == null) {
      return null;
    }
    final identity = identityForCardId(avoidId);
    return switch (insight.avoidReason) {
      CoachAvoidReason.runEnd => strings.coachAvoidRunEndSuffix(
        card: identity,
        opponent: opponent,
      ),
      CoachAvoidReason.collecting || null => strings.coachAvoidCollectingSuffix(
        card: identity,
        opponent: opponent,
        rank: insight.avoidRank,
        suit: insight.avoidSuit,
      ),
    };
  }

  static String _situationKey(CoachingInsight insight) {
    final ids = [...insight.highlightCardIds]..sort();
    // Subject/avoid params re-animate the callout when the message materially
    // changes even though the ringed cards did not (e.g. the hold-back card
    // changes, or a banner's number moves).
    final extras = [
      if (insight.avoidCardId != null) 'a:${insight.avoidCardId}',
      // The hold-back attribution (_avoidSuffix) names the opponent and the
      // reason — and the collecting reason renders the rank/suit. The avoid
      // card can stay the same while who-is-dangerous or why flips (North's
      // run-end → East collecting the rank), re-wording the warning; key the
      // attribution so that re-fires the callout instead of mutating silently.
      if (insight.avoidOpponent != null) 'ao:${insight.avoidOpponent!.name}',
      if (insight.avoidReason != null) 'ar:${insight.avoidReason!.name}',
      if (insight.avoidRank != null) 'ark:${insight.avoidRank!.name}',
      if (insight.avoidSuit != null) 'asu:${insight.avoidSuit!.name}',
      if (insight.discardCardId != null) 'd:${insight.discardCardId}',
      if (insight.subjectSeat != null) 's:${insight.subjectSeat!.name}',
      // Self vs target: scorePosture and fiftyHold render materially
      // different copy for the same subject seat depending on this bit. Today
      // self is always the south seat so the s:<seat> token differs anyway,
      // but the key must carry the dimension, not lean on that invariant.
      if (insight.subjectSeat != null) 'self:${insight.subjectIsSelf}',
      if (insight.subjectValue != null) 'v:${insight.subjectValue}',
      // benchmarkAlert / opening hints render the requirement in their copy;
      // without this token a raise re-worded the text but never re-keyed the
      // callout animation.
      if (insight.openingRequirement != null) 'o:${insight.openingRequirement}',
    ].join(',');
    return '${insight.category.name}:${ids.join(',')}:$extras';
  }
}
