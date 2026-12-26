import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../domain/classic_hareeg/game/classic_hareeg_table_play_planner.dart'
    show ClassicHareegMeldSuggestion;
import '../../../../domain/classic_hareeg/models/player_seat.dart';
import '../../../../domain/classic_hareeg/models/playing_card.dart';
import '../../../../domain/classic_hareeg/rules/opening_rules.dart'
    show PlacedMeld;
import '../../../../l10n/app_strings.dart';
import '../../../core/cards/card_theme.dart';
import '../coach/coach_highlighting.dart';
import '../table_flight_geometry.dart' show resolveStockPileRect;
import '../table_meld_drop_resolver.dart';
import '../table_view_scale.dart';
import 'opponent_seat_rails.dart';
import 'seat_plate.dart';
import 'seat_meld_lane.dart';
import 'south_hand_fan.dart';
import 'south_meld_controls.dart';
import 'table_center_area.dart';

export '../table_meld_drop_target.dart' show TableMeldDropTarget;
export 'seat_meld_lane.dart'
    show
        TableMeldDropPredicate,
        TableMeldDropHandler,
        TableMeldRetractPredicate,
        TableMeldRetractHandler;

/// Physical table layout for the active Classic Hareeg round.
class PhysicalTablePlayfield extends StatelessWidget {
  /// Creates the table playfield.
  const PhysicalTablePlayfield({
    super.key,
    this.showSouthControls = true,
    required this.theme,
    required this.stockCount,
    required this.discardPile,
    required this.topDiscard,
    required this.pendingDiscard,
    required this.cardCounts,
    required this.tableMelds,
    required this.southCards,
    required this.selectedIds,
    required this.onCardTap,
    required this.onCardLongPress,
    required this.onReorderHand,
    required this.canDiscardCard,
    required this.canPlayCardOnTable,
    required this.canPlaceMeldOnTable,
    required this.canPlayCardOnMeld,
    required this.canRetractMeld,
    required this.onDiscardCard,
    required this.onPlayCardOnTable,
    required this.onPlayCardOnMeld,
    required this.onRetractMeld,
    required this.canDrawStock,
    required this.canTakeDiscard,
    required this.canReturnDiscard,
    required this.canClaimFifty,
    required this.canReturnOpeningMelds,
    required this.onDrawStock,
    required this.onTakeDiscard,
    required this.onReturnDiscard,
    required this.onClaimFifty,
    required this.onReturnOpeningMelds,
    required this.fiftySecondsRemaining,
    required this.fiftyTotalSeconds,
    required this.fiftyPulse,
    required this.meldRequirement,
    required this.meldSelectionValue,
    required this.meldSelectionValid,
    required this.meldSelectionHasOpened,
    required this.onPlaySelectedMeld,
    required this.meldSuggestions,
    required this.showMeldSuggestions,
    required this.onMeldSuggestion,
    required this.isHumanTurn,
    required this.isCpuRunning,
    required this.currentSeat,
    required this.activeSeats,
    this.southFlashCardId,
    this.coachHighlighting = CoachHighlighting.none,
    this.onTapMeld,
    this.revealedHands = const <PlayerSeat, List<HareegCard>>{},
    this.onExpandRevealedHand,
    this.seatScores = const <PlayerSeat, int>{},
    this.eliminationScore = 31,
    this.centerStock = false,
  });

  /// Whether the stock sits at the table's centre beside the discard (the
  /// live table) rather than in the bottom-start corner. The replay surface
  /// keeps the corner: its geometry is frozen and restated elsewhere.
  final bool centerStock;

  /// Running match score per seat, shown on the CPU seat plates. Empty when
  /// the surface has no match score (the plates then show hand size only).
  final Map<PlayerSeat, int> seatScores;

  /// Score at which a seat is eliminated; drives the plates' danger arc.
  final int eliminationScore;

  /// Active card theme.
  final HareegCardTheme theme;

  /// Cards remaining in stock.
  final int stockCount;

  /// Face-up discard pile, ordered from oldest to newest.
  final List<HareegCard> discardPile;

  /// Top face-up discard.
  final HareegCard? topDiscard;

  /// Pending discard that must be used or returned.
  final HareegCard? pendingDiscard;

  /// Current hand size per seat.
  final Map<PlayerSeat, int> cardCounts;

  /// Melds on the table, grouped by owner.
  final Map<PlayerSeat, List<PlacedMeld>> tableMelds;

  /// South hand in display order.
  final List<HareegCard> southCards;

  /// Selected card ids in the human hand.
  final Set<String> selectedIds;

  /// Tap fallback for selecting cards.
  final ValueChanged<HareegCard> onCardTap;

  /// Long-press handler for inspecting a visible card.
  final ValueChanged<HareegCard> onCardLongPress;

  /// Player-initiated reorder inside the hand. Receives the dragged card
  /// and the target slot index in the displayed hand order; the orchestrator
  /// persists the change in its local hand order list.
  final void Function(HareegCard card, int targetIndex) onReorderHand;

  /// Whether a card can be dropped onto the discard pile.
  final bool Function(HareegCard card) canDiscardCard;

  /// Whether a card can be dropped onto the table meld surface (covers /
  /// replacements / new melds — used by the runtime to actually dispatch
  /// when the player releases on the lane).
  final bool Function(HareegCard card) canPlayCardOnTable;

  /// Whether a card can be dropped to place a NEW meld (no covers / no
  /// joker replacements). Used as the highlight predicate on the south
  /// seat's wide meld lane so the lane does not glow when the dragged card
  /// is only a cover candidate.
  final bool Function(HareegCard card) canPlaceMeldOnTable;

  /// Whether a card can be dropped onto a specific placed meld.
  final TableMeldDropPredicate canPlayCardOnMeld;

  /// Whether a specific placed meld can be taken back this turn.
  final TableMeldRetractPredicate canRetractMeld;

  /// Runs the discard/return-pending action for a dropped card.
  final ValueChanged<HareegCard> onDiscardCard;

  /// Runs a table play action for a dropped card or selected group.
  final ValueChanged<HareegCard> onPlayCardOnTable;

  /// Runs a cover/replacement action for a specific placed meld.
  final TableMeldDropHandler onPlayCardOnMeld;

  /// Runs the take-back action for a specific placed meld.
  final TableMeldRetractHandler onRetractMeld;

  /// True when stock can be drawn.
  final bool canDrawStock;

  /// True when the top discard can be taken.
  final bool canTakeDiscard;

  /// True when the pending discard can be returned.
  final bool canReturnDiscard;

  /// True when Fifty can be claimed.
  final bool canClaimFifty;

  /// True when staged opening melds can be taken back.
  final bool canReturnOpeningMelds;

  /// Draw callback.
  final VoidCallback onDrawStock;

  /// Take discard callback.
  final VoidCallback onTakeDiscard;

  /// Return pending discard callback.
  final VoidCallback onReturnDiscard;

  /// Fifty callback.
  final VoidCallback onClaimFifty;

  /// Return opening melds callback.
  final VoidCallback onReturnOpeningMelds;

  /// Whether the south seat's meld and opening controls render.
  ///
  /// Defaults to true so live play is untouched. Replay passes false: the
  /// meld and opening-requirement chip describe decisions a reviewer cannot
  /// make, so on a passive table they are not merely inert, they are
  /// misleading.
  final bool showSouthControls;

  /// Seconds left in the Fifty window.
  final int? fiftySecondsRemaining;

  /// Total Fifty timer duration.
  final int fiftyTotalSeconds;

  /// One-shot Fifty pulse flag.
  final bool fiftyPulse;

  /// Current opening requirement.
  final int meldRequirement;

  /// Value of the currently selected meld when valid, else null.
  final int? meldSelectionValue;

  /// True when the selected cards form a single playable meld action.
  final bool meldSelectionValid;

  /// True when the south seat has already opened this round.
  final bool meldSelectionHasOpened;

  /// Tap handler that plays the currently selected meld, or null when no
  /// valid selection is in flight.
  final VoidCallback? onPlaySelectedMeld;

  /// Legal table meld options for the current selected cards, rendered as
  /// cards on the table rather than as a command row.
  final List<ClassicHareegMeldSuggestion> meldSuggestions;

  /// Whether suggestions are allowed by table-aid preferences.
  final bool showMeldSuggestions;

  /// Runs a suggested meld action.
  final ValueChanged<String> onMeldSuggestion;

  /// Whether the human seat can interact now.
  final bool isHumanTurn;

  /// Whether a CPU action loop is currently running.
  final bool isCpuRunning;

  /// Seat whose turn is active.
  final PlayerSeat currentSeat;

  /// Seats still active in the match.
  final Set<PlayerSeat> activeSeats;

  /// Card id in the south hand that should briefly render as invalid — a
  /// visual cue tied to the Strict +3 mistake toast.
  final String? southFlashCardId;

  /// Coach-highlight projection for the active hint. Drives the rings on the
  /// south hand, the top discard (pickup), the stock (draw), and the table
  /// melds (cover). Defaults to [CoachHighlighting.none] (nothing rings).
  final CoachHighlighting coachHighlighting;

  /// Tap-to-place on a meld; see [SeatMeldLane.onTapPlace].
  final TableMeldTapPlaceHandler? onTapMeld;

  /// Opponent hands to render face up, keyed by seat.
  ///
  /// Empty on every surface except a full-visibility study sandbox. Visibility
  /// is rendering and only rendering: nothing downstream of this map reaches
  /// the rules engine, the CPU policies, or what South is allowed to do.
  final Map<PlayerSeat, List<HareegCard>> revealedHands;

  /// Opens the read-only expanded view of a revealed hand.
  final ValueChanged<PlayerSeat>? onExpandRevealedHand;

  /// Face-up cards for [seat], or empty when that hand stays hidden.
  List<HareegCard> _revealed(PlayerSeat seat) =>
      revealedHands[seat] ?? const <HareegCard>[];

  /// The expand handler for [seat], or null when there is nothing revealed to
  /// expand — so a hidden hand has no tap target at all.
  VoidCallback? _expandHandler(PlayerSeat seat) {
    final open = onExpandRevealedHand;
    if (open == null || _revealed(seat).isEmpty) {
      return null;
    }
    return () => open(seat);
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return LayoutBuilder(
      builder: (context, constraints) {
        final tableWidth = constraints.maxWidth;
        final tableHeight = constraints.maxHeight;
        final compact = tableHeight <= 360 || tableWidth <= 700;
        final tableCardSize = compact ? const Size(40, 56) : const Size(50, 70);
        final meldCardSize = compact ? const Size(32, 44) : const Size(38, 54);
        final sideMeldCardSize = compact
            ? const Size(28, 40)
            : const Size(34, 48);
        final handCardSize = compact ? const Size(36, 50) : const Size(48, 68);
        final opponentCardSize = compact
            ? const Size(26, 36)
            : const Size(32, 44);
        final sideRailWidth = compact ? 46.0 : 56.0;
        // Side control rail is intentionally small — it only carries the
        // Meld CTA. Sort lives in Settings now; the player rearranges by
        // dragging cards in their hand. Sizes match the reference's
        // unobtrusive bottom-right pill.
        final controlWidth = compact ? 60.0 : 72.0;
        final bottomHandHeight = handCardSize.height + (compact ? 12 : 18);
        final edgeInset = (tableWidth * 0.026)
            .clamp(compact ? 14.0 : 20.0, compact ? 30.0 : 52.0)
            .toDouble();
        final topInset = (tableHeight * 0.032)
            .clamp(compact ? 8.0 : 12.0, compact ? 16.0 : 28.0)
            .toDouble();
        // Stock pile lives at the literal bottom-left corner (see the PRD
        // wood reference). The hand starts to the right of the corner pile.
        // Everything above stock on the left edge belongs to the west seat
        // (rail + meld lane).
        final stockBottom = compact ? 6.0 : 10.0;
        final stockReservedHeight = tableCardSize.height + (compact ? 32 : 42);
        final southMeldBottom = handCardSize.height + (compact ? 10.0 : 18.0);
        // The lane must absorb the height delta a meld card picks up when
        // tapped to expand (`_TableMeldStack.expandedScale`). Sizing the
        // lane for the expanded card means the bottom-anchored content
        // keeps its resting position and the extra headroom is added
        // invisibly above, into the empty table-center band — never down
        // into the south hand area where the expansion used to crop.
        const meldExpandedScaleRegular = 1.26;
        const meldExpandedScaleCompact = 1.16;
        final southMeldHeight =
            (compact
                ? meldCardSize.height * meldExpandedScaleCompact
                : meldCardSize.height * meldExpandedScaleRegular) +
            (compact ? 12.0 : 16.0);
        // Side rail (opponent hand) shrinks to a compact deck-stack hint —
        // 5 backs in compact, 6 in regular — and is centered on the table's
        // vertical axis. Earlier versions anchored this under the north hand,
        // which made west/east drift upward instead of mirroring the fixed
        // four-seat geometry.
        final sideRailVisibleCount = compact ? 5 : 6;
        const sideRailGap = 16.0;
        final sideRailHeight =
            opponentCardSize.height + (sideRailVisibleCount - 1) * sideRailGap;
        final sideRailMinTop =
            topInset + opponentCardSize.height + (compact ? 8.0 : 12.0);
        final sideRailMaxTop =
            tableHeight -
            stockBottom -
            stockReservedHeight -
            sideRailHeight -
            (compact ? 8.0 : 12.0);
        final sideRailTop = ((tableHeight - sideRailHeight) * 0.5)
            .clamp(sideRailMinTop, math.max(sideRailMinTop, sideRailMaxTop))
            .toDouble();
        // West/east meld lanes use the full safe vertical budget between the
        // north hand and the south hand. The rail itself stays centered; the
        // meld lane should only scroll when it exhausts this whole side area.
        final sideMeldTop = topInset + (compact ? 2.0 : 4.0);
        final sideMeldBottomSafe = tableHeight - (compact ? 12.0 : 16.0);
        final sideMeldHeight = math.max(0.0, sideMeldBottomSafe - sideMeldTop);
        // Side meld lanes are wide enough for two columns of rotated melds so
        // they fill into the empty band toward the table centre (a tidy
        // cluster from the side player's own view) instead of one long edge
        // strip that scrolls. The width must agree with `resolveTableMeldSlot`
        // in table_flight_geometry.dart so placement flights land on-slot.
        final sideMeldColumnWidth =
            sideMeldCardSize.height + (compact ? 8.0 : 10.0);
        final sideMeldColumnGap = compact ? 8.0 : 12.0;
        final sideMeldLanePadding = compact ? 8.0 : 12.0;
        final sideMeldWidth =
            sideMeldColumnWidth * 2 + sideMeldColumnGap + sideMeldLanePadding;
        final sideMeldGap = compact ? 6.0 : 10.0;
        final horizontalMeldInset = (tableWidth * 0.25)
            .clamp(compact ? 126.0 : 210.0, compact ? 180.0 : 390.0)
            .toDouble();
        // Discard pile occupies a generous hit rectangle so the player can
        // drop within a wide forgiving zone around the visible pile.
        final pileWidth = tableCardSize.width + (compact ? 34 : 44);
        final pileHeight = tableCardSize.height + (compact ? 30 : 40);
        final discardHitWidth = pileWidth + (compact ? 60 : 90);
        final discardHitHeight = pileHeight + (compact ? 50 : 70);
        final discardLeft = (tableWidth - discardHitWidth) * 0.5;
        final discardTop = (tableHeight - discardHitHeight) * 0.5;
        final controlBottom = (tableHeight * 0.035)
            .clamp(compact ? 12.0 : 18.0, compact ? 24.0 : 34.0)
            .toDouble();
        final handRightInset =
            controlWidth + edgeInset + (compact ? 10.0 : 16.0);
        final handHorizontalInset = math.max(
          handRightInset,
          compact ? 70.0 : 96.0,
        );
        final fiftyDiameter = compact ? 42.0 : 54.0;
        final visibleDiscardLeft =
            discardLeft + (discardHitWidth - pileWidth) / 2;
        final visibleDiscardTop =
            discardTop + (discardHitHeight - pileHeight) / 2;
        // The Fifty claim is its own deliberate control, so the cue ring sits
        // clear BESIDE the discard card rather than overlapping it — tapping
        // the card is always a plain pickup, tapping the ring is the conscious
        // claim. The stock is on the pile's left and north's melds are above
        // it, so the right side is the free one. Clamped on-screen.
        final rightOfDiscard =
            visibleDiscardLeft + pileWidth + (compact ? 6.0 : 8.0);
        final fiftyCueLeft = rightOfDiscard
            .clamp(0.0, tableWidth - fiftyDiameter)
            .toDouble();
        final fiftyCueTop =
            (visibleDiscardTop + (pileHeight - fiftyDiameter) / 2)
                .clamp(0.0, tableHeight - fiftyDiameter)
                .toDouble();
        // The suggestion rack normally floats just above the hand. Once the
        // player has melds there, it moves above them and right of the
        // discard, where it covers neither; it may reach over the east lane,
        // but stops short of the column its first melds use.
        final hasSouthMelds = tableMelds[PlayerSeat.south]?.isNotEmpty ?? false;
        final meldSuggestionBottom = hasSouthMelds
            ? southMeldBottom + meldCardSize.height + (compact ? 10.0 : 14.0)
            : southMeldBottom + (compact ? 12.0 : 18.0);
        final meldSuggestionLeft = hasSouthMelds ? rightOfDiscard : 0.0;
        final meldSuggestionRight = hasSouthMelds
            ? edgeInset + sideRailWidth + sideMeldGap + sideMeldColumnWidth
            : 0.0;
        final activeFiftySeconds = isHumanTurn ? fiftySecondsRemaining : null;

        // Seat plates (design contract 7.2). North sits beside its rail;
        // west / east sit above theirs, inside the rail column so they never
        // reach into the side meld lanes.
        final stockRect = resolveStockPileRect(Size(tableWidth, tableHeight));
        final northStack = cardBackStackSize(
          count: cardCounts[PlayerSeat.north] ?? 0,
          axis: Axis.horizontal,
          cardSize: opponentCardSize,
          visibleCount: compact ? 9 : 12,
        );
        final northCueWidth = northStack.width + (compact ? 18 : 24);
        final northCueHeight = northStack.height + (compact ? 14 : 18);
        final medallion = SeatPlate.medallionSize(compact: compact);
        Widget seatPlate(PlayerSeat seat, Axis axis) => SeatPlate(
          label: strings.seatLabelWithPosition(seat),
          name: strings.opponentName(seat),
          cardCount: cardCounts[seat] ?? 0,
          score: seatScores[seat],
          eliminationScore: eliminationScore,
          active: currentSeat == seat,
          thinking: isCpuRunning && currentSeat == seat,
          eliminated: !activeSeats.contains(seat),
          compact: compact,
          axis: axis,
        );
        Widget sideRail(PlayerSeat seat, {required bool alignRight}) =>
            OpponentSideRail(
              theme: theme,
              count: cardCounts[seat] ?? 0,
              cardSize: opponentCardSize,
              active: currentSeat == seat,
              thinking: isCpuRunning && currentSeat == seat,
              eliminated: !activeSeats.contains(seat),
              alignRight: alignRight,
              compact: compact,
              faceUpCards: _revealed(seat),
              onExpand: _expandHandler(seat),
              expandLabel: strings.branchStudyHandExpand(seat),
            );
        Widget stockPile() => TableStockPile(
          theme: theme,
          count: stockCount,
          cardSize: tableCardSize,
          compact: compact,
          canDraw: isHumanTurn && canDrawStock,
          onDraw: onDrawStock,
          coachHighlight: coachHighlighting.highlightStock,
        );
        Widget meldLane(
          PlayerSeat seat, {
          Key? key,
          required Size cardSize,
          bool Function(HareegCard card)? canAcceptTable,
          int quarterTurns = 0,
        }) => SeatMeldLane(
          key: key,
          theme: theme,
          owner: seat,
          melds: tableMelds[seat] ?? const <PlacedMeld>[],
          cardSize: cardSize,
          compact: compact,
          canAcceptTable: canAcceptTable ?? ((_) => false),
          onAcceptTable: onPlayCardOnTable,
          canAcceptMeld: canPlayCardOnMeld,
          onAcceptMeld: onPlayCardOnMeld,
          canRetractMeld: canRetractMeld,
          onRetractMeld: onRetractMeld,
          onTapPlace: onTapMeld,
          onCardLongPress: onCardLongPress,
          quarterTurns: quarterTurns,
          coachHighlighting: coachHighlighting,
        );

        // Discard drop is handled by [_DiscardPile] itself so a card released
        // ON the pile gets routed (the previous wide field rectangle was
        // hidden behind the pile's tap gesture detector and the drop
        // candidate never reached it).
        final table = Stack(
          fit: StackFit.expand,
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: topInset,
              left: 0,
              right: 0,
              child: OpponentHandRail(
                theme: theme,
                count: cardCounts[PlayerSeat.north] ?? 0,
                cardSize: opponentCardSize,
                active: currentSeat == PlayerSeat.north,
                thinking: isCpuRunning && currentSeat == PlayerSeat.north,
                eliminated: !activeSeats.contains(PlayerSeat.north),
                compact: compact,
                faceUpCards: _revealed(PlayerSeat.north),
                onExpand: _expandHandler(PlayerSeat.north),
                expandLabel: strings.branchStudyHandExpand(PlayerSeat.north),
              ),
            ),
            // On the end side of the north rail: the start-side corner is
            // where the coach card docks.
            PositionedDirectional(
              top: topInset + math.max(0.0, (northCueHeight - medallion) / 2),
              start: tableWidth / 2 + northCueWidth / 2 + (compact ? 8 : 12),
              child: seatPlate(PlayerSeat.north, Axis.horizontal),
            ),
            Positioned(
              left: edgeInset,
              width: sideRailWidth,
              bottom: tableHeight - sideRailTop + (compact ? 6 : 10),
              child: Center(child: seatPlate(PlayerSeat.west, Axis.vertical)),
            ),
            Positioned(
              right: edgeInset,
              width: sideRailWidth,
              bottom: tableHeight - sideRailTop + (compact ? 6 : 10),
              child: Center(child: seatPlate(PlayerSeat.east, Axis.vertical)),
            ),
            Positioned(
              left: edgeInset,
              top: sideRailTop,
              width: sideRailWidth,
              height: sideRailHeight,
              child: SizedBox.expand(
                key: const ValueKey('west-opponent-rail'),
                child: sideRail(PlayerSeat.west, alignRight: false),
              ),
            ),
            Positioned(
              right: edgeInset,
              top: sideRailTop,
              width: sideRailWidth,
              height: sideRailHeight,
              child: SizedBox.expand(
                key: const ValueKey('east-opponent-rail'),
                child: sideRail(PlayerSeat.east, alignRight: true),
              ),
            ),
            if (!centerStock)
              Positioned(
                left: compact ? 6 : 10,
                bottom: stockBottom,
                child: stockPile(),
              ),
            Positioned(
              top: discardTop,
              left: discardLeft,
              child: TableDiscardPile(
                theme: theme,
                discardPile: discardPile,
                topDiscard: topDiscard,
                pendingDiscard: pendingDiscard,
                cardSize: tableCardSize,
                // Tapping the card is always a plain pickup — never a Fifty
                // claim. Claiming Fifty is a deliberate, separate action behind
                // the cue ring, so a player picking the card up to meld can't
                // accidentally commit to a claim just because the window is
                // live. (A pickup during the window still scores a Fifty if the
                // turn finishes on the thrown card; it just isn't a binding
                // claim with the wrong-claim penalty.)
                canTake: isHumanTurn && canTakeDiscard,
                canReturn: isHumanTurn && canReturnDiscard,
                onTake: onTakeDiscard,
                onReturn: onReturnDiscard,
                onCardLongPress: onCardLongPress,
                canAcceptDiscard: canDiscardCard,
                onAcceptDiscard: onDiscardCard,
                compact: compact,
                coachHighlightTop:
                    topDiscard != null &&
                    coachHighlighting.highlights(topDiscard!.id),
              ),
            ),
            Positioned(
              top: topInset + opponentCardSize.height + (compact ? 18 : 24),
              left: horizontalMeldInset,
              right: horizontalMeldInset,
              height: compact ? 58 : 70,
              child: meldLane(
                PlayerSeat.north,
                key: const ValueKey('north-meld-lane'),
                cardSize: meldCardSize,
              ),
            ),
            Positioned(
              left: edgeInset + sideRailWidth + sideMeldGap,
              top: sideMeldTop,
              width: sideMeldWidth,
              height: sideMeldHeight,
              child: SizedBox.expand(
                key: const ValueKey('west-meld-lane'),
                child: meldLane(
                  PlayerSeat.west,
                  cardSize: sideMeldCardSize,
                  quarterTurns: 1,
                ),
              ),
            ),
            Positioned(
              right: edgeInset + sideRailWidth + sideMeldGap,
              top: sideMeldTop,
              width: sideMeldWidth,
              height: sideMeldHeight,
              child: SizedBox.expand(
                key: const ValueKey('east-meld-lane'),
                child: meldLane(
                  PlayerSeat.east,
                  cardSize: sideMeldCardSize,
                  quarterTurns: 3,
                ),
              ),
            ),
            Positioned(
              left: horizontalMeldInset,
              right: horizontalMeldInset,
              bottom: southMeldBottom,
              height: southMeldHeight,
              child: meldLane(
                PlayerSeat.south,
                cardSize: meldCardSize,
                // Lane glow is reserved for new-meld drops; covers and
                // joker replacements light up the per-meld stack instead.
                canAcceptTable: canPlaceMeldOnTable,
              ),
            ),
            // The stock sits at the centre beside the discard, like the
            // pot on a real table; layered above the discard and the meld lanes' empty headroom so a tap on
            // the pile always draws (see resolveStockPileRect).
            if (centerStock)
              Positioned.fromRect(rect: stockRect, child: stockPile()),
            if (activeFiftySeconds != null)
              Positioned(
                left: fiftyCueLeft,
                top: fiftyCueTop,
                child: TableFiftyCue(
                  secondsRemaining: activeFiftySeconds,
                  totalSeconds: fiftyTotalSeconds,
                  pulse: fiftyPulse,
                  diameter: fiftyDiameter,
                  canClaim: canClaimFifty,
                  onClaim: onClaimFifty,
                ),
              ),
            if (showMeldSuggestions && meldSuggestions.isNotEmpty)
              Positioned(
                left: meldSuggestionLeft,
                right: meldSuggestionRight,
                bottom: meldSuggestionBottom,
                child: Align(
                  alignment: hasSouthMelds
                      ? Alignment.bottomLeft
                      : Alignment.bottomCenter,
                  child: MeldSuggestionRack(
                    theme: theme,
                    suggestions: meldSuggestions,
                    cardSize: compact ? const Size(26, 36) : const Size(30, 42),
                    onTapSuggestion: onMeldSuggestion,
                    onCardLongPress: onCardLongPress,
                  ),
                ),
              ),
            if (showSouthControls)
              Positioned(
                right: edgeInset,
                bottom: controlBottom,
                width: controlWidth,
                child: SouthSideControls(
                  meldRequirement: meldRequirement,
                  meldSelectionValue: meldSelectionValue,
                  meldSelectionValid: meldSelectionValid,
                  meldSelectionHasOpened: meldSelectionHasOpened,
                  onPlaySelectedMeld: onPlaySelectedMeld,
                  compact: compact,
                  canReturnOpeningMelds: isHumanTurn && canReturnOpeningMelds,
                  onReturnOpeningMelds: onReturnOpeningMelds,
                ),
              ),
            Positioned(
              left: handHorizontalInset,
              right: handHorizontalInset,
              bottom: compact ? 0 : 2,
              height: bottomHandHeight,
              child: SouthHandFan(
                theme: theme,
                cards: southCards,
                selectedIds: selectedIds,
                pendingId: pendingDiscard?.id,
                flashCardId: southFlashCardId,
                cardSize: handCardSize,
                draggable: true,
                onTap: onCardTap,
                onLongPress: onCardLongPress,
                onReorder: onReorderHand,
                coachHighlighting: coachHighlighting,
              ),
            ),
          ],
        );
        // Covers reach a meld from anywhere over it, even where another
        // layer (south lane, hand band, controls) is painted on top.
        return TableMeldDropResolver(
          dragCardSize: handCardSize * TableViewScale.of(context),
          canAccept: canPlayCardOnMeld,
          onAccept: onPlayCardOnMeld,
          child: table,
        );
      },
    );
  }
}
