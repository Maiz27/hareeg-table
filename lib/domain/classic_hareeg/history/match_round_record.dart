import '../models/player_seat.dart';
import '../persistence/persistence_codec.dart';
import '../rules/match_progression_rules.dart';

/// How one finished round of a match scored, for the end-of-match breakdown.
class MatchRoundRecord {
  /// Creates a round record.
  MatchRoundRecord({
    required this.round,
    required this.outcome,
    required this.winner,
    required Map<PlayerSeat, int> points,
    required Map<PlayerSeat, int> totals,
  }) : points = Map.unmodifiable(points),
       totals = Map.unmodifiable(totals);

  /// Builds the record for [round] from the scores before and after it.
  factory MatchRoundRecord.fromScores({
    required int round,
    required RoundProgressResult result,
    required Map<PlayerSeat, int> previousScores,
    required Map<PlayerSeat, int> scores,
  }) {
    return MatchRoundRecord(
      round: round,
      outcome: result.type,
      winner: result.winner,
      points: {
        for (final entry in scores.entries)
          entry.key: entry.value - (previousScores[entry.key] ?? 0),
      },
      totals: scores,
    );
  }

  /// Restores a record; throws [FormatException] when malformed.
  factory MatchRoundRecord.fromJson(Map<String, Object?> json) {
    final round = asJsonInt(json['round']);
    final outcome = RoundOutcomeType.values
        .where((value) => value.name == json['outcome'])
        .firstOrNull;
    final winnerName = asJsonString(json['winner']);
    final winner = winnerName == null ? null : PlayerSeat.fromName(winnerName);
    if (round == null ||
        round < 1 ||
        outcome == null ||
        (winnerName != null && winner == null)) {
      throw const FormatException('Invalid match round record.');
    }
    return MatchRoundRecord(
      round: round,
      outcome: outcome,
      winner: winner,
      points: _seatInts(json['points']),
      totals: _seatInts(json['totals']),
    );
  }

  /// Round number, from 1.
  final int round;

  /// How the round ended.
  final RoundOutcomeType outcome;

  /// Seat that finished the round, or null for a draw.
  final PlayerSeat? winner;

  /// Points each seat took this round (negative for the finisher's bonus).
  final Map<PlayerSeat, int> points;

  /// Each seat's running match score after this round.
  final Map<PlayerSeat, int> totals;

  /// Serializes this record.
  Map<String, Object?> toJson() => {
    'round': round,
    'outcome': outcome.name,
    if (winner != null) 'winner': winner!.name,
    'points': {for (final e in points.entries) e.key.name: e.value},
    'totals': {for (final e in totals.entries) e.key.name: e.value},
  };

  static Map<PlayerSeat, int> _seatInts(Object? raw) {
    final map = asJsonMap(raw);
    if (map == null) {
      throw const FormatException('Invalid match round record scores.');
    }
    final decoded = <PlayerSeat, int>{};
    for (final entry in map.entries) {
      final seat = PlayerSeat.fromName(entry.key);
      final value = asJsonInt(entry.value);
      if (seat == null || value == null) {
        throw const FormatException('Invalid match round record scores.');
      }
      decoded[seat] = value;
    }
    return decoded;
  }
}

/// Adds [record] to [records], replacing any earlier record of its round
/// (a round is scored once; a re-run must not duplicate it).
List<MatchRoundRecord> withRoundRecord(
  List<MatchRoundRecord> records,
  MatchRoundRecord record,
) {
  return List.unmodifiable(
    [
      for (final existing in records)
        if (existing.round != record.round) existing,
      record,
    ]..sort((a, b) => a.round.compareTo(b.round)),
  );
}
