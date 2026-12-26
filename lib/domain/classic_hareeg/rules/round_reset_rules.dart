import '../models/player_seat.dart';
import '../models/playing_card.dart';

/// When a hand may ask for a new deal, and when the table grants it.
abstract final class ClassicHareegRoundResetRules {
  /// Duplicate pairs that qualify a hand by themselves.
  static const int qualifyingPairs = 4;

  /// Duplicate pairs that qualify a hand holding at least one joker.
  static const int qualifyingPairsWithJoker = 3;

  /// Whether [hand] has enough duplicates to ask for a reset.
  ///
  /// Jokers only lower the bar once, from four pairs to three. Two jokers do
  /// not make up for a second missing pair.
  static bool handQualifies(List<HareegCard> hand) {
    final pairs = duplicatePairCount(hand);
    return pairs >= qualifyingPairs ||
        (pairs >= qualifyingPairsWithJoker && hand.any((card) => card.isJoker));
  }

  /// Number of pairs of cards in [hand] with the same rank and suit.
  ///
  /// Each card belongs to one pair, so with three or more decks a third copy
  /// adds nothing and a fourth makes a second pair.
  static int duplicatePairCount(List<HareegCard> hand) {
    final copies = <CardIdentity, int>{};
    for (final card in hand) {
      final identity = card.identity;
      if (identity != null) {
        copies[identity] = (copies[identity] ?? 0) + 1;
      }
    }
    return copies.values.fold(0, (pairs, count) => pairs + count ~/ 2);
  }

  /// Whether a vote passes: at least half of the voters agree.
  static bool votePasses(Iterable<bool> votes) {
    final agrees = votes.where((agrees) => agrees).length;
    return votes.isNotEmpty && agrees * 2 >= votes.length;
  }
}

/// Every vote on one round reset request, and what they decided.
class RoundResetBallot {
  /// Creates a ballot from the complete [votes] (true agrees).
  RoundResetBallot(Map<PlayerSeat, bool> votes)
    : votes = Map.unmodifiable({
        for (final seat in PlayerSeat.values) seat: ?votes[seat],
      });

  static const _prefix = 'round-reset:';

  /// Vote per voting seat, in seat order.
  final Map<PlayerSeat, bool> votes;

  /// Whether the reset was granted.
  bool get passed => ClassicHareegRoundResetRules.votePasses(votes.values);

  /// Transcript id, for example
  /// `round-reset:passed:east=agree,north=refuse,west=agree`.
  ///
  /// The outcome is spelled out next to the votes so a damaged recording is
  /// caught instead of replaying the other way.
  String get actionId {
    final outcome = passed ? 'passed' : 'refused';
    final ballots = [
      for (final vote in votes.entries)
        '${vote.key.name}=${vote.value ? 'agree' : 'refuse'}',
    ];
    return '$_prefix$outcome:${ballots.join(',')}';
  }

  /// Whether [actionId] claims to be a round reset, well formed or not.
  static bool isRoundResetId(String actionId) => actionId.startsWith(_prefix);

  /// Reads a transcript id back, or null when it is malformed or its outcome
  /// contradicts its votes.
  static RoundResetBallot? fromActionId(String actionId) {
    if (!isRoundResetId(actionId)) {
      return null;
    }
    final votes = <PlayerSeat, bool>{};
    for (final ballot in actionId.split(':').last.split(',')) {
      final parts = ballot.split('=');
      final seat = PlayerSeat.fromName(parts.first);
      if (seat == null) {
        return null;
      }
      votes[seat] = parts.last == 'agree';
    }
    final decoded = RoundResetBallot(votes);
    // Only the exact text this class writes counts: anything reordered,
    // repeated, misspelled or contradictory encodes differently.
    return decoded.actionId == actionId ? decoded : null;
  }
}
