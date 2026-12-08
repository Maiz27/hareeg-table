import '../../domain/classic_hareeg/game/round_seed_algorithm.dart';
import '../../domain/classic_hareeg/models/player_seat.dart';

/// How much risk a CPU seat takes on when it bets on a Fifty.
///
/// Real players don't all take the same chances late in a match: one goes out
/// for −1 the moment they can, another holds on to chase a Fifty for −3. Each
/// CPU seat gets one temperament per match, picked from the match seed, so
/// opponents feel different from match to match while a match still replays
/// the same way.
enum CpuTemperament {
  /// Holds a finish only when the odds are clearly good, and never when being
  /// caught would eliminate it.
  cautious(riskWeight: 1.5),

  /// Holds when the expected gain beats the expected cost.
  balanced(riskWeight: 1),

  /// Takes the bet when the odds are close.
  daring(riskWeight: 0.5);

  const CpuTemperament({required this.riskWeight});

  /// Multiplier on the expected cost of being caught: above 1 the seat
  /// demands better odds before holding, below 1 it accepts closer ones.
  final double riskWeight;

  /// Whether this temperament refuses any hold where being caught would
  /// eliminate the seat.
  bool get vetoesEliminationRisk => this == CpuTemperament.cautious;

  /// The temperament [seat] plays with in the match dealt from [matchSeed].
  ///
  /// A pure function of its inputs, identical on every runtime, so the same
  /// seed gives the same temperaments on replay and in the full-game sweeps.
  /// A match whose seed is unknown (a save from before match seeds were kept,
  /// restored past its first round) plays every seat [balanced].
  static CpuTemperament forSeat({
    required int? matchSeed,
    required PlayerSeat seat,
  }) {
    if (matchSeed == null) {
      return CpuTemperament.balanced;
    }
    var hash = 0x811c9dc5; // FNV-1a 32-bit offset basis.
    void mix(int value) {
      hash = (hash ^ (value & 0xffffffff)) & 0xffffffff;
      hash = fnvMultiply32(hash);
    }

    // Deal seeds are 32-bit, and shifts past bit 31 differ on compiled
    // JavaScript, so only the low 32 bits feed the hash.
    mix(matchSeed);
    mix(seat.index);
    // FNV's low bits mix poorly; fold the high half in before bucketing.
    final folded = (hash ^ (hash >>> 16)) & 0xffff;
    return CpuTemperament.values[folded % CpuTemperament.values.length];
  }
}
