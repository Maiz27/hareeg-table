import '../models/classic_hareeg_setup.dart';
import '../models/player_seat.dart';
import '../models/playing_card.dart';
import '../persistence/persistence_codec.dart';
import '../rules/opening_rules.dart';
import 'classic_hareeg_discard_history.dart';
import 'classic_hareeg_match_snapshot_v1.dart';
import 'classic_hareeg_round.dart';
import 'classic_hareeg_turn_journal.dart';
import 'round_seed_algorithm.dart';

/// Serializable active Classic Hareeg match state.
///
/// Lives in the domain layer so the rules-engine seam can describe full game
/// state in a JSON-friendly form without depending on the data/persistence
/// layer.
///
/// The wire format lives in a sibling file (`classic_hareeg_match_snapshot_v1
/// .dart`) so the model stays focused on shape and a future schema version
/// can be added without touching this file beyond the dispatcher.
///
/// ## Schema evolution
///
/// The `version` field on the wire format stays at v1; new optional fields
/// are added with backward-compatible defaults so existing installs keep
/// resuming through an app update. The current additions are:
///
/// - `discardHistory` — per-round CPU discard memory. Missing field falls
///   back to an empty history; older saves replay as if CPU memory just
///   reset for the round (the prior behaviour). When the wire format
///   needs an incompatible change instead, bump to a `v2.dart` sibling and
///   register it on the dispatcher.
/// - `roundResetRefusedSeats` and `roundPlayStarted`: round reset state,
///   written only when it says something the board does not. Missing fields
///   mean nobody was refused and the board itself shows whether play began.
class ClassicHareegMatchSnapshot {
  /// Creates a saved match snapshot.
  const ClassicHareegMatchSnapshot({
    required this.setup,
    required this.hands,
    required this.stock,
    required this.discardPile,
    required this.starter,
    required this.currentSeat,
    required this.turnPhase,
    required this.savedAt,
    this.seed,
    this.matchSeed,
    this.tableMelds = const {},
    this.pendingDiscard,
    this.openingState,
    this.scores = const {},
    this.activeSeats = const [
      PlayerSeat.south,
      PlayerSeat.east,
      PlayerSeat.north,
      PlayerSeat.west,
    ],
    this.roundNumber = 1,
    this.removedSeats = const [],
    this.fiftyWindowOpenedAt,
    this.fiftyWindowDiscarder,
    this.fiftyWindowIsFirstDealtRound,
    this.activeFiftyClaimCardId,
    this.activeFiftyClaimDiscarder,
    this.activeFiftyClaimIsFirstDealtRound,
    this.activeFiftyProofActions,
    this.windowedTakeCardId,
    this.windowedTakeDiscarder,
    this.windowedTakeIsFirstDealtRound,
    this.discardHistoryEvents = const [],
    this.turnJournal,
    this.roundSeedAlgorithm,
    this.previousDiscardSeat,
    this.discardNextSequence,
    this.lastReturnedPendingDiscard,
    this.roundResetRefusedSeats = const [],
    this.roundPlayStarted = false,
  });

  /// Restores a saved match from JSON-compatible data, dispatching to the
  /// decoder for the schema version embedded in [json].
  ///
  /// Routing goes through [decodeWithSchemaVersion] so future versions can
  /// register additional decoders without changing call sites.
  factory ClassicHareegMatchSnapshot.fromJson(Map<String, Object?> json) {
    return decodeWithSchemaVersion<ClassicHareegMatchSnapshot>(
      json,
      decoders: {matchSnapshotV1Version: decodeMatchSnapshotV1},
      fallbackVersion: matchSnapshotV1Version,
    );
  }

  /// Setup values active for the saved match.
  final ClassicHareegSetup setup;

  /// Cards held by each seat.
  final Map<PlayerSeat, List<HareegCard>> hands;

  /// Seed used to shuffle the current dealt round, when known.
  ///
  /// This is v1-additive. Older saves do not contain the seed, so reports for
  /// those restored matches include a null seed instead of inventing one.
  final int? seed;

  /// Seed the match's first round was dealt with, carried into every later
  /// round. Match-wide choices that must replay the same way (each CPU's
  /// temperament) derive from it.
  ///
  /// This is v1-additive. Older saves do not contain it; restoring one on its
  /// first round recovers it from [seed], otherwise it stays null.
  final int? matchSeed;

  /// [matchSeed], recovered from [seed] for an older save still on its first
  /// round, where the round seed is the match seed.
  int? get recoveredMatchSeed => matchSeed ?? (roundNumber == 1 ? seed : null);

  /// Exact-position discard attribution, including an intentionally absent one.
  /// [turnJournal] distinguishes exact saves from legacy geometric inference.
  final PlayerSeat? previousDiscardSeat;

  /// Next discard-memory sequence, including gaps left by retracted pickups.
  final int? discardNextSequence;
  final ({PlayerSeat seat, String cardId})? lastReturnedPendingDiscard;

  /// Face-down stock cards.
  final List<HareegCard> stock;

  /// Face-up discard pile.
  final List<HareegCard> discardPile;

  /// Melds already played onto the table by each seat.
  final Map<PlayerSeat, List<PlacedMeld>> tableMelds;

  /// Seat that started the current round.
  final PlayerSeat starter;

  /// Seat whose turn is active.
  final PlayerSeat currentSeat;

  /// Current turn phase.
  final TurnPhase turnPhase;

  /// Pending discard card that must be used or returned.
  final HareegCard? pendingDiscard;

  /// Opening benchmark state for the active round.
  final OpeningState? openingState;

  /// Match scores before the active round result is applied.
  final Map<PlayerSeat, int> scores;

  /// Seats still active in the match.
  final List<PlayerSeat> activeSeats;

  /// One-based dealt round number for first-round Fifty rules.
  final int roundNumber;

  /// Seats removed from the current round by hard-table mistakes.
  final List<PlayerSeat> removedSeats;

  /// Time the current Fifty claim window opened, if a window is active.
  final DateTime? fiftyWindowOpenedAt;

  /// True discarder of the open Fifty window's card, persisted verbatim.
  ///
  /// Restore prefers this over geometrically guessing the discarder from
  /// seating order, which mis-attributes the Fifty penalty once seats have
  /// been removed from the round. Older saves without this field fall back
  /// to the legacy geometric guess for backward compatibility.
  final PlayerSeat? fiftyWindowDiscarder;

  /// Whether the open Fifty window belongs to the first dealt round, persisted
  /// verbatim so the -1 (vs -3) scoring exception survives a save/restore
  /// instead of being re-derived from [roundNumber]. Older saves without this
  /// field fall back to the legacy `roundNumber == 1` derivation.
  final bool? fiftyWindowIsFirstDealtRound;

  /// Physical id of the claimed card when a Fifty proof turn was active at
  /// save time, or null. Exact snapshots retain the staged plays; legacy
  /// rollback snapshots return them to the hand and resume the proof from
  /// its start. This claim provenance is independent of the open timer.
  final String? activeFiftyClaimCardId;

  /// Seat whose discard was claimed during the active proof turn, or null.
  final PlayerSeat? activeFiftyClaimDiscarder;

  /// Whether the active proof claim carried the first-dealt-round exception.
  final bool? activeFiftyClaimIsFirstDealtRound;

  /// Unplayed actions of the claimant's validated Fifty finish, in order.
  /// The CPU follows these; a human may choose a different legal play.
  /// Exact saves preserve the remaining plan rather than choosing another
  /// valid finish after resume. Absent on legacy rollback saves or when an
  /// off-script action requires replanning from the current board.
  final List<String>? activeFiftyProofActions;

  /// Physical id of a windowed discard the current seat took via plain
  /// take-discard (not claim-fifty) while the Fifty window was open, or null.
  ///
  /// Persisted so a mid-turn save/restore keeps the Fifty provenance: without
  /// it, a finish on the taken card after restore would silently score a normal
  /// -1 instead of the -3 Fifty. v1-additive — absent in older saves.
  final String? windowedTakeCardId;

  /// Seat whose discard the windowed take lifted, or null. Charged the Fifty
  /// penalty when the take-discard turn finishes on that card.
  final PlayerSeat? windowedTakeDiscarder;

  /// Whether the windowed take carried the first-dealt-round -1 exception.
  final bool? windowedTakeIsFirstDealtRound;

  /// Time the snapshot was saved.
  final DateTime savedAt;

  /// Per-round CPU discard memory captured at save time.
  ///
  /// Stored as the chronological [DiscardEvent] stream so restore can replay
  /// each event through the live `recordDiscard` / `recordPickup` paths and
  /// rebuild derived indices without the wire format duplicating them.
  final List<DiscardEvent> discardHistoryEvents;

  /// Active-turn provenance for an exact position. Absent on legacy saves,
  /// whose staged plays were rolled back before serialization.
  final ClassicHareegTurnJournalSnapshot? turnJournal;

  /// Null only on recordings/saves made before deal arithmetic was versioned.
  final RoundSeedAlgorithm? roundSeedAlgorithm;

  /// Seats whose round reset request the table refused this round.
  final List<PlayerSeat> roundResetRefusedSeats;

  /// Whether an action was already applied this round.
  ///
  /// Usually the board says so by itself. It cannot when the starter laid
  /// melds and took them back, or when a rollback save returned them to the
  /// hand, so the live controller records the fact here. Read
  /// [isBeforeFirstPlay], which combines both, rather than this flag.
  final bool roundPlayStarted;

  /// Whether the board still looks exactly as it was dealt.
  bool get boardLooksUntouched =>
      turnPhase == TurnPhase.action &&
      currentSeat == starter &&
      pendingDiscard == null &&
      discardPile.isEmpty &&
      discardHistoryEvents.isEmpty &&
      removedSeats.isEmpty &&
      tableMelds.values.every((melds) => melds.isEmpty);

  /// Whether nobody has played since the deal.
  bool get isBeforeFirstPlay => !roundPlayStarted && boardLooksUntouched;

  /// Converts the snapshot to JSON-compatible data in the current schema.
  Map<String, Object?> toJson() => encodeMatchSnapshotV1(this);
}
