import 'package:material_ui/material_ui.dart';

import '../../../../domain/classic_hareeg/models/player_seat.dart';
import '../../../../l10n/app_strings.dart';
import '../../../core/theme/lounge_tokens.dart';

/// Where a round reset request stands.
enum RoundResetStage {
  /// The player's hand qualifies: ask the table, or keep it.
  offer,

  /// A CPU asked, and the player has not voted yet.
  playerVote,

  /// The other votes are coming in.
  counting,

  /// The vote passed; the round is about to be dealt again.
  passed,

  /// The vote failed; play carries on.
  refused,
}

/// Everything the round reset panel shows.
@immutable
class RoundResetView {
  /// Creates a view of [requester]'s request.
  const RoundResetView({
    required this.stage,
    required this.requester,
    this.votes = const {},
    this.lineSeed = 0,
  });

  /// Where the request stands.
  final RoundResetStage stage;

  /// The seat that asked, or that may ask.
  final PlayerSeat requester;

  /// Votes revealed so far, in the order they were given (true agrees).
  final Map<PlayerSeat, bool> votes;

  /// Picks which spoken line each seat uses.
  final int lineSeed;

  /// This view moved to [stage], with [votes] when they changed.
  RoundResetView at(RoundResetStage stage, {Map<PlayerSeat, bool>? votes}) =>
      RoundResetView(
        stage: stage,
        requester: requester,
        votes: votes ?? this.votes,
        lineSeed: lineSeed,
      );
}

/// The round reset question and its votes, over the middle of the table.
///
/// It leaves the hand in view, because the hand is what the player decides on.
class RoundResetPanel extends StatelessWidget {
  /// Creates the panel. [onAnswer] gets true for asking or agreeing.
  const RoundResetPanel({
    required this.view,
    required this.onAnswer,
    this.offerBody,
    super.key,
  });

  /// What to show.
  final RoundResetView view;

  /// Called with the player's choice.
  final ValueChanged<bool> onAnswer;

  /// Replaces the usual line under the player's own offer. A lesson teaches
  /// here, because its step banner would cover the panel.
  final String? offerBody;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final byPlayer = view.requester == PlayerSeat.south;
    final title = switch (view.stage) {
      RoundResetStage.offer => strings.roundResetOfferTitle,
      RoundResetStage.passed => strings.roundResetPassed,
      RoundResetStage.refused => strings.roundResetRefused,
      RoundResetStage.playerVote || RoundResetStage.counting =>
        byPlayer
            ? strings.roundResetYouAsked
            : strings.roundResetSeatAsked(view.requester),
    };
    final body = switch (view.stage) {
      RoundResetStage.offer => offerBody ?? strings.roundResetOfferBody,
      RoundResetStage.playerVote => strings.roundResetVoteBody,
      _ => null,
    };
    final (yes, no) = switch (view.stage) {
      RoundResetStage.offer => (strings.roundResetAsk, strings.roundResetKeep),
      RoundResetStage.playerVote => (
        strings.roundResetAgree,
        strings.roundResetRefuse,
      ),
      _ => (null, null),
    };

    return Container(
      key: const ValueKey('round-reset-panel'),
      constraints: const BoxConstraints(maxWidth: 380),
      padding: const EdgeInsets.symmetric(
        horizontal: LoungeTokens.space4,
        vertical: LoungeTokens.space3,
      ),
      decoration: BoxDecoration(
        color: LoungeTokens.panel.withValues(alpha: 0.96),
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        border: Border.all(color: LoungeTokens.lineSoft),
        boxShadow: LoungeTokens.elevationL3,
      ),
      // Scrolls rather than overflows at large text sizes.
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Semantics(
              liveRegion: true,
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: LoungeTokens.titleSmall,
              ),
            ),
            if (body != null) ...[
              const SizedBox(height: LoungeTokens.space1),
              Text(
                body,
                textAlign: TextAlign.center,
                style: LoungeTokens.bodyMuted,
              ),
            ],
            for (final MapEntry(key: seat, value: agrees)
                in view.votes.entries) ...[
              const SizedBox(height: LoungeTokens.space1),
              _VoteLine(
                key: ValueKey('round-reset-vote-${seat.name}'),
                name: strings.seatLabel(seat),
                agrees: agrees,
                line: seat == PlayerSeat.south
                    ? (agrees
                          ? strings.roundResetAgree
                          : strings.roundResetRefuse)
                    : strings.roundResetVoteLine(
                        agrees: agrees,
                        variant: view.lineSeed + seat.index,
                      ),
              ),
            ],
            if (yes != null && no != null) ...[
              const SizedBox(height: LoungeTokens.space3),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      key: const ValueKey('round-reset-no'),
                      onPressed: () => onAnswer(false),
                      child: Text(no, textAlign: TextAlign.center),
                    ),
                  ),
                  const SizedBox(width: LoungeTokens.space3),
                  Expanded(
                    child: FilledButton(
                      key: const ValueKey('round-reset-yes'),
                      onPressed: () => onAnswer(true),
                      child: Text(yes, textAlign: TextAlign.center),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// One seat's vote: an icon for the answer, then what the seat said.
class _VoteLine extends StatelessWidget {
  const _VoteLine({
    required this.name,
    required this.agrees,
    required this.line,
    super.key,
  });

  final String name;
  final bool agrees;
  final String line;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return MergeSemantics(
      child: Semantics(
        liveRegion: true,
        child: Row(
          children: [
            Icon(
              agrees ? Icons.check_circle_outline : Icons.cancel_outlined,
              size: 18,
              color: agrees
                  ? LoungeTokens.coachHighlight
                  : LoungeTokens.stateInvalid,
              semanticLabel: agrees
                  ? strings.roundResetAgree
                  : strings.roundResetRefuse,
            ),
            const SizedBox(width: LoungeTokens.space2),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$name: ',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: line),
                  ],
                ),
                style: LoungeTokens.body,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
