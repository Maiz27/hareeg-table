import 'package:flutter/foundation.dart';

import '../domain/classic_hareeg/game/round_seed_algorithm.dart';
import '../domain/classic_hareeg/models/player_seat.dart';

/// Every name a CPU opponent can have, in English and Arabic.
///
/// Changing the length or order of this list renames the opponents of matches
/// already played, because names are derived from the match and never stored.
/// Changing a spelling in place is safe.
const List<({String english, String arabic})> opponentNamePool = [
  (english: 'Omar', arabic: 'عمر'),
  (english: 'Amna', arabic: 'آمنة'),
  (english: 'Khalid', arabic: 'خالد'),
  (english: 'Huda', arabic: 'هدى'),
  (english: 'Hassan', arabic: 'حسن'),
  (english: 'Salma', arabic: 'سلمى'),
  (english: 'Yousif', arabic: 'يوسف'),
  (english: 'Mona', arabic: 'منى'),
];

/// The names one match's three CPU opponents play under.
///
/// A pure function of the match seed, identical on every runtime, so a
/// resumed match, its replay and its history entry agree without anything
/// being stored. Hand it to `AppStrings.withOpponents`; widgets then read
/// names through `AppStrings.seatLabel` as they always did.
@immutable
class OpponentNames {
  /// Names for the match dealt from [matchSeed].
  ///
  /// A null seed (a match from before seeds were kept) gives no names.
  const OpponentNames(this.matchSeed);

  /// No names: seats keep their directional labels, as in guided practice.
  static const none = OpponentNames(null);

  /// Seed of the match's first deal, or null when it is unknown.
  final int? matchSeed;

  static const _cpuSeats = [PlayerSeat.east, PlayerSeat.north, PlayerSeat.west];

  /// The name of the opponent on [seat], or null for the human seat and for a
  /// match without names.
  ({String english, String arabic})? nameFor(PlayerSeat seat) {
    final seed = matchSeed;
    if (seed == null || !_cpuSeats.contains(seat)) {
      return null;
    }
    // Draw without replacement, one seat at a time, so names are distinct.
    final remaining = [...opponentNamePool];
    for (final cpuSeat in _cpuSeats) {
      final name = remaining.removeAt(_draw(seed, cpuSeat, remaining.length));
      if (cpuSeat == seat) {
        return name;
      }
    }
    return null;
  }

  static int _draw(int seed, PlayerSeat seat, int count) {
    var hash = 0x811c9dc5; // FNV-1a 32-bit offset basis.
    void mix(int value) {
      hash = fnvMultiply32((hash ^ (value & 0xffffffff)) & 0xffffffff);
    }

    // The salt keeps a name from giving away the seat's CPU temperament,
    // which hashes the same seed and seat.
    mix(0x6e616d65);
    mix(seed);
    mix(seat.index);
    // FNV's low bits mix poorly; fold the high half in before bucketing.
    return ((hash ^ (hash >>> 16)) & 0xffff) % count;
  }

  @override
  bool operator ==(Object other) =>
      other is OpponentNames && other.matchSeed == matchSeed;

  @override
  int get hashCode => matchSeed.hashCode;
}
