part of 'game_table_screen.dart';

// The round reset vote, held after the deal and before anyone plays.

extension _RoundResetFlow on _GameTableScreenState {
  /// Long enough to read one spoken line before the next vote.
  static final _voteBeat = LoungeTokens.motionEmphasis * 3;
  static final _outcomeDwell = LoungeTokens.motionEmphasis * 6;

  /// Offers the player a reset, then lets each CPU that wants one ask.
  ///
  /// The opening turn waits for this, even when a CPU starts. Returns whether
  /// play may go on with this deal; false means the table is gone or was dealt
  /// again, and the new deal runs its own turn flow.
  Future<bool> _settleRoundResets() async {
    const human = PlayerSeat.south;
    if (_controller.canRequestRoundReset(human)) {
      final asks = await _askRoundReset(RoundResetStage.offer, human);
      if (!mounted || (asks && await _holdRoundResetVote())) {
        return false;
      }
    }
    while (mounted) {
      final requester = CpuRoundReset.nextRequester(_controller);
      if (requester == null) {
        break;
      }
      final agrees = await _askRoundReset(
        RoundResetStage.playerVote,
        requester,
      );
      if (!mounted || await _holdRoundResetVote(playerVote: agrees)) {
        return false;
      }
    }
    if (!mounted) {
      return false;
    }
    _showRoundReset(null);
    return true;
  }

  /// Runs the round reset lesson: the player asks, the table votes, and the
  /// new hand is dealt. Keeping the hand explains the lesson and asks again.
  Future<void> _teachRoundReset(PracticeTableRun run) async {
    while (mounted && run.asksForRoundReset) {
      final asks = await _askRoundReset(
        RoundResetStage.offer,
        PlayerSeat.south,
      );
      if (!mounted) return;
      if (asks) {
        await _holdRoundResetVote();
        return;
      }
      run.explainKeptHand();
    }
  }

  /// Puts a question to the player and waits for the answer.
  Future<bool> _askRoundReset(
    RoundResetStage stage,
    PlayerSeat requester,
  ) async {
    final answer = _roundResetAnswer = Completer<bool>();
    // The panel goes up first: it locks the table, so nobody can play a card
    // while the save below is written.
    _showRoundReset(
      RoundResetView(
        stage: stage,
        requester: requester,
        lineSeed: _controller.seed ?? 0,
      ),
    );
    // A fresh match has no save yet, and the player may leave at the question.
    await _persistAndMaybeFinish();
    return answer.future;
  }

  void _answerRoundReset(bool answer) {
    final pending = _roundResetAnswer;
    _roundResetAnswer = null;
    pending?.complete(answer);
  }

  /// Reveals the votes on the request now on the table, then applies them.
  ///
  /// Returns whether to stop: the round was dealt again, or the table is gone.
  Future<bool> _holdRoundResetVote({bool? playerVote}) async {
    final view = _roundReset!;
    final cpuVotes = CpuRoundReset.votesFor(
      _controller,
      requester: view.requester,
    );
    final shown = {PlayerSeat.south: ?playerVote};
    _showRoundReset(view.at(RoundResetStage.counting, votes: {...shown}));
    for (final MapEntry(key: seat, value: agrees) in cpuVotes.entries) {
      await Future<void>.delayed(_pacedDelay(_voteBeat));
      if (!mounted) return true;
      shown[seat] = agrees;
      _showRoundReset(view.at(RoundResetStage.counting, votes: {...shown}));
    }
    await Future<void>.delayed(_pacedDelay(_voteBeat));
    if (!mounted) return true;

    final redeal = _controller
        .resolveRoundReset(requester: view.requester, votes: shown)
        ?.redeal;
    PracticeTableActionSubmission? lesson;
    if (redeal != null) {
      lesson = _practiceRun?.completeRoundReset(redeal);
      _dealSnapshot(redeal);
    }
    _showRoundReset(
      view.at(
        redeal != null ? RoundResetStage.passed : RoundResetStage.refused,
        votes: shown,
      ),
    );
    // Saved before the result is read, so leaving now cannot undo the vote.
    await _persistAndMaybeFinish();
    if (!mounted) return true;
    await Future<void>.delayed(_pacedDelay(_outcomeDwell));
    if (!mounted) return true;

    if (redeal == null) {
      return false;
    }
    _showRoundReset(null);
    if (lesson != null) {
      await _playOpeningDealIfNeeded();
      if (mounted) _handlePracticeProgress(lesson);
      return true;
    }
    _scheduleTurnFlow();
    return true;
  }
}
