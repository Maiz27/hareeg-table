part of 'classic_hareeg_game_controller.dart';

/// What settling a round reset request did.
class RoundResetResolution {
  /// Creates a resolution.
  const RoundResetResolution({required this.ballot, required this.redeal});

  /// The recorded votes.
  final RoundResetBallot ballot;

  /// The new deal to continue from, or null when the request was refused.
  final ClassicHareegMatchSnapshot? redeal;

  /// Whether the reset was granted.
  bool get passed => redeal != null;
}

/// Round reset requests: who may ask, who votes, and settling the vote.
extension _RoundReset on ClassicHareegGameController {
  bool get _isRoundResetWindowOpen =>
      roundResetsEnabled &&
      !_roundPlayStarted &&
      !_wasRedealt &&
      _roundOutcome == null;

  bool _canRequestRoundReset(PlayerSeat seat) =>
      _isRoundResetWindowOpen &&
      _activeSeats.contains(seat) &&
      !_roundResetRefusedSeats.contains(seat) &&
      _roundResetVotersFor(seat).isNotEmpty &&
      ClassicHareegRoundResetRules.handQualifies(_hands[seat] ?? const []);

  List<PlayerSeat> _roundResetVotersFor(PlayerSeat requester) {
    final voters = <PlayerSeat>[];
    for (
      var seat = requester.nextAntiClockwise;
      seat != requester;
      seat = seat.nextAntiClockwise
    ) {
      if (_activeSeats.contains(seat)) {
        voters.add(seat);
      }
    }
    return List.unmodifiable(voters);
  }

  RoundResetResolution? _resolveRoundReset({
    required PlayerSeat requester,
    required Map<PlayerSeat, bool> votes,
    required DateTime? savedAt,
  }) {
    final voters = _roundResetVotersFor(requester);
    if (!_canRequestRoundReset(requester) ||
        votes.length != voters.length ||
        !voters.every(votes.containsKey)) {
      return null;
    }

    final ballot = RoundResetBallot(votes);
    final recorder = _recorder;
    if (recorder != null) {
      recorder.recordAction(
        seat: requester,
        roundNumber: _roundNumber,
        phase: _phase,
        actionId: ballot.actionId,
      );
      recorder.diagnostics.record(
        category: MatchDiagnosticCategory.rules,
        type: 'roundReset',
        roundNumber: _roundNumber,
        seat: requester,
        phase: _phase,
        data: {'actionId': ballot.actionId},
      );
    }

    if (!ballot.passed) {
      _roundResetRefusedSeats.add(requester);
      return RoundResetResolution(ballot: ballot, redeal: null);
    }
    _wasRedealt = true;
    return RoundResetResolution(
      ballot: ballot,
      redeal: _matchFlow.redealSnapshot(roundSeed: _seed, savedAt: savedAt),
    );
  }
}
