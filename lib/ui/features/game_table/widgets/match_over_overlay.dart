import 'package:material_ui/material_ui.dart';

import '../../../../domain/classic_hareeg/history/match_round_record.dart';
import '../../../../domain/classic_hareeg/models/player_seat.dart';
import '../../../../domain/classic_hareeg/rules/match_progression_rules.dart';
import '../../../../l10n/app_strings.dart';
import '../../../core/motion/celebration.dart';
import '../../../core/theme/lounge_tokens.dart';

/// Dedicated, full-table landscape overlay shown when a match ends.
///
/// Kept deliberately separate from the round-score overlay: this is the
/// match-level summary surface (final standings + match actions) and is the
/// home for a richer post-match breakdown later (per-round history, the setup
/// recap). Living in the table means the match ends without leaving landscape —
/// no rotation, and the rematch restarts in place.
class MatchOverOverlay extends StatelessWidget {
  /// Creates the match-over overlay.
  const MatchOverOverlay({
    super.key,
    required this.result,
    required this.progress,
    required this.roundsPlayed,
    required this.eliminatedRound,
    required this.onRematch,
    required this.onReturnToMenu,
    required this.onExportReport,
    this.highContrast = false,
    this.archiveSaveFailed = false,
    this.onRetryArchive,
    this.roundRecords = const [],
  });

  /// Final round result that ended the match.
  final RoundProgressResult result;

  /// Match progress after the final round (scores, winner, active seats).
  final MatchProgressState progress;

  /// One-based count of dealt rounds played in the match.
  final int roundsPlayed;

  /// Round in which each seat was eliminated, when known.
  final Map<PlayerSeat, int> eliminatedRound;

  /// How each round scored, in order; may start late for an older save.
  final List<MatchRoundRecord> roundRecords;

  /// Starts a new match with the same setup, in place.
  final VoidCallback onRematch;
  final bool archiveSaveFailed;
  final VoidCallback? onRetryArchive;

  /// Returns to the main menu.
  final VoidCallback onReturnToMenu;

  /// Exports the completed match report.
  final VoidCallback onExportReport;

  /// Whether the high-contrast card profile is active.
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    // Every phone in landscape: all four places have to fit without scrolling.
    final compact = MediaQuery.sizeOf(context).height < 440;
    final winner = progress.matchWinner;

    final rows = PlayerSeat.values.toList()
      ..sort((left, right) {
        final order = _scoreFor(left).compareTo(_scoreFor(right));
        if (order != 0) {
          return order;
        }
        if (left == winner) return -1;
        if (right == winner) return 1;
        return left.index.compareTo(right.index);
      });

    final overlay = GestureDetector(
      key: const ValueKey('match-over-overlay'),
      // Terminal surface: swallow background taps so the finished table behind
      // it can't be interacted with. The actions below are the only way out.
      behavior: HitTestBehavior.opaque,
      onTap: () {},
      child: ColoredBox(
        color: Colors.black.withValues(alpha: highContrast ? 0.78 : 0.58),
        child: SafeArea(
          child: Center(
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: compact ? 14 : 22,
                vertical: compact ? 10 : 18,
              ),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth: 760,
                  maxHeight: MediaQuery.sizeOf(context).height - 24,
                ),
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: highContrast
                        ? Colors.black.withValues(alpha: 0.98)
                        : null,
                    // A warm pool of light over the winner's name: the
                    // close of a match is solemn-warm, not loud (end-of-match
                    // design, section 3).
                    gradient: highContrast
                        ? null
                        : RadialGradient(
                            center: const Alignment(-0.7, -1.1),
                            radius: 1.3,
                            colors: [
                              Color.lerp(
                                LoungeTokens.panel,
                                LoungeTokens.accent,
                                0.16,
                              )!.withValues(alpha: 0.98),
                              LoungeTokens.panel.withValues(alpha: 0.97),
                            ],
                          ),
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(
                      color: highContrast
                          ? LoungeTokens.highContrastSelected
                          : LoungeTokens.lineSoft,
                      width: highContrast ? 2 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.40),
                        blurRadius: 30,
                        offset: const Offset(0, 14),
                      ),
                    ],
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(compact ? 12 : 18),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        _Header(
                          winner: winner,
                          result: result,
                          compact: compact,
                        ),
                        SizedBox(height: compact ? 10 : 14),
                        Flexible(
                          child: SingleChildScrollView(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                _SideBySideWhenWide(
                                  gap: compact ? 12 : 16,
                                  first: _Standings(
                                    rows: rows,
                                    progress: progress,
                                    winner: winner,
                                    eliminatedRound: eliminatedRound,
                                    compact: compact,
                                  ),
                                  second: roundRecords.isEmpty
                                      ? null
                                      : _RoundBreakdown(
                                          records: roundRecords,
                                          seats: rows,
                                          compact: compact,
                                        ),
                                ),
                                SizedBox(height: compact ? 8 : 12),
                                Text(
                                  strings.roundsPlayed(roundsPlayed),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: LoungeTokens.textPrimary.withValues(
                                      alpha: 0.66,
                                    ),
                                    fontSize: compact ? 11 : 13,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        SizedBox(height: compact ? 12 : 16),
                        if (archiveSaveFailed) ...[
                          Text(
                            strings.archiveSaveFailed,
                            textAlign: TextAlign.center,
                          ),
                          TextButton(
                            onPressed: onRetryArchive,
                            child: Text(strings.historyRetry),
                          ),
                        ],
                        _Actions(
                          compact: compact,
                          onRematch: archiveSaveFailed ? null : onRematch,
                          onReturnToMenu: onReturnToMenu,
                          onExportReport: onExportReport,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    // You won: fireworks and confetti over the standings, once.
    if (winner != PlayerSeat.south) return overlay;
    return Stack(
      fit: StackFit.expand,
      children: [
        overlay,
        const Positioned.fill(child: CelebrationFireworks()),
      ],
    );
  }

  int _scoreFor(PlayerSeat seat) => progress.scores[seat] ?? 0;
}

class _Header extends StatelessWidget {
  const _Header({
    required this.winner,
    required this.result,
    required this.compact,
  });

  final PlayerSeat? winner;
  final RoundProgressResult result;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final headline = winner == null
        ? strings.matchOver
        : strings.matchWinnerHeadline(winner!);
    final resultLine = switch (result.type) {
      RoundOutcomeType.fiftyFinish => strings.wonByFifty,
      RoundOutcomeType.normalFinish => strings.wonByFinish,
      RoundOutcomeType.draw => strings.roundDrawn,
    };
    final medallion = compact ? 46.0 : 58.0;
    return Row(
      children: [
        Container(
          width: medallion,
          height: medallion,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: const RadialGradient(
              center: Alignment(-0.3, -0.45),
              colors: [LoungeTokens.surfaceSpotlight, LoungeTokens.surface],
            ),
            border: Border.all(color: LoungeTokens.accent, width: 1.6),
            boxShadow: [
              BoxShadow(
                color: LoungeTokens.accent.withValues(alpha: 0.35),
                blurRadius: 18,
              ),
            ],
          ),
          child: Icon(
            Icons.emoji_events_outlined,
            color: LoungeTokens.accent,
            size: compact ? 22 : 28,
          ),
        ),
        SizedBox(width: compact ? 12 : 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                strings.matchOver.toUpperCase(),
                style: LoungeTokens.overline.copyWith(
                  color: LoungeTokens.accent,
                  fontSize: compact ? 10 : 11.5,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                headline,
                style: LoungeTokens.display.copyWith(
                  color: LoungeTokens.accent,
                  fontSize: compact ? 24 : 32,
                  height: 1.02,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                resultLine,
                style: LoungeTokens.bodyMuted.copyWith(
                  fontSize: compact ? 11.5 : 13,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Standings and round table next to each other, so a landscape phone shows
/// both at once; stacked when there is no room for two columns.
class _SideBySideWhenWide extends StatelessWidget {
  const _SideBySideWhenWide({
    required this.first,
    required this.second,
    required this.gap,
  });

  final Widget first;
  final Widget? second;
  final double gap;

  static const _minWidth = 520.0;

  @override
  Widget build(BuildContext context) {
    final second = this.second;
    if (second == null) return first;
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < _minWidth) {
          return Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              first,
              SizedBox(height: gap),
              second,
            ],
          );
        }
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(child: first),
            SizedBox(width: gap),
            Expanded(child: second),
          ],
        );
      },
    );
  }
}

class _Standings extends StatelessWidget {
  const _Standings({
    required this.rows,
    required this.progress,
    required this.winner,
    required this.eliminatedRound,
    required this.compact,
  });

  final List<PlayerSeat> rows;
  final MatchProgressState progress;
  final PlayerSeat? winner;
  final Map<PlayerSeat, int> eliminatedRound;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            LoungeTokens.surfaceSpotlight.withValues(alpha: 0.55),
            LoungeTokens.surface.withValues(alpha: 0.45),
          ],
        ),
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        border: Border.all(color: LoungeTokens.line.withValues(alpha: 0.20)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        child: Column(
          children: [
            for (var i = 0; i < rows.length; i++) ...[
              _StandingRow(
                key: ValueKey('match-over-standing-${rows[i].name}'),
                rank: i + 1,
                seat: rows[i],
                score: progress.scores[rows[i]] ?? 0,
                isWinner: rows[i] == winner,
                isEliminated: !progress.activeSeats.contains(rows[i]),
                eliminatedRound: eliminatedRound[rows[i]],
                compact: compact,
              ),
              if (i < rows.length - 1)
                Divider(
                  height: 1,
                  color: LoungeTokens.line.withValues(alpha: 0.14),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StandingRow extends StatelessWidget {
  const _StandingRow({
    required this.rank,
    required this.seat,
    required this.score,
    required this.isWinner,
    required this.isEliminated,
    required this.compact,
    this.eliminatedRound,
    super.key,
  });

  final int rank;
  final PlayerSeat seat;
  final int score;
  final bool isWinner;
  final bool isEliminated;
  final bool compact;
  final int? eliminatedRound;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final footnote = eliminatedRound == null
        ? strings.eliminated
        : strings.eliminatedInRound(eliminatedRound!);
    final accent = isWinner ? LoungeTokens.accent : LoungeTokens.textPrimary;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: isWinner
            ? LoungeTokens.stateSelectedGlow.withValues(alpha: 0.30)
            : Colors.transparent,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: compact ? 10 : 12,
          vertical: compact ? 7 : 9,
        ),
        child: Row(
          children: [
            SizedBox(
              width: 26,
              child: Text(
                '$rank.',
                style: TextStyle(
                  color: isWinner
                      ? LoungeTokens.accent
                      : LoungeTokens.textMuted,
                  fontSize: compact ? 13 : 15,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
            Icon(
              isWinner ? Icons.emoji_events_outlined : Icons.person_outline,
              color: isWinner
                  ? LoungeTokens.accent
                  : LoungeTokens.textMuted.withValues(alpha: 0.70),
              size: compact ? 16 : 19,
            ),
            SizedBox(width: compact ? 8 : 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    strings.seatLabel(seat),
                    style: TextStyle(
                      color: accent,
                      fontSize: compact ? 13 : 15,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  if (isEliminated && !isWinner)
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Text(
                        footnote,
                        style: TextStyle(
                          color: LoungeTokens.textPrimary.withValues(
                            alpha: 0.60,
                          ),
                          fontSize: compact ? 10 : 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            Text(
              '$score',
              style: TextStyle(
                color: accent,
                fontSize: compact ? 14 : 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  const _Actions({
    required this.compact,
    required this.onRematch,
    required this.onReturnToMenu,
    required this.onExportReport,
  });

  final bool compact;
  final VoidCallback? onRematch;
  final VoidCallback onReturnToMenu;
  final VoidCallback onExportReport;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('match-over-overlay-menu'),
            onPressed: onReturnToMenu,
            icon: const Icon(Icons.home_outlined, size: 18),
            label: Text(strings.returnToMenu),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: OutlinedButton.icon(
            key: const ValueKey('match-over-overlay-export'),
            onPressed: onExportReport,
            icon: const Icon(Icons.file_upload_outlined, size: 18),
            label: Text(strings.exportMatchReport),
          ),
        ),
        SizedBox(width: compact ? 8 : 10),
        Expanded(
          child: FilledButton.icon(
            key: const ValueKey('match-over-overlay-rematch'),
            onPressed: onRematch,
            icon: const Icon(Icons.refresh, size: 18),
            label: Text(strings.newMatchSameSetup),
          ),
        ),
      ],
    );
  }
}

/// Round-by-round score table: one row per round with each seat's points,
/// the finisher's cell marked (flame for a Fifty), then the totals.
class _RoundBreakdown extends StatelessWidget {
  const _RoundBreakdown({
    required this.records,
    required this.seats,
    required this.compact,
  });

  final List<MatchRoundRecord> records;

  /// Column order: the standings order, so columns read like the ranking.
  final List<PlayerSeat> seats;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final fontSize = compact ? 11.0 : 12.5;
    final muted = LoungeTokens.textPrimary.withValues(alpha: 0.62);
    final cellPadding = EdgeInsets.symmetric(
      vertical: compact ? 4 : 6,
      horizontal: 4,
    );

    Widget headerCell(String text, {TextAlign align = TextAlign.center}) =>
        Padding(
          padding: cellPadding,
          child: Text(
            text,
            textAlign: align,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              color: muted,
              fontSize: fontSize,
              fontWeight: FontWeight.w700,
            ),
          ),
        );

    Widget pointsCell(MatchRoundRecord record, PlayerSeat seat) {
      final points = record.points[seat];
      final isFinisher = record.winner == seat;
      final isFifty =
          isFinisher && record.outcome == RoundOutcomeType.fiftyFinish;
      final text = points == null ? '–' : _signed(points);
      return Padding(
        padding: cellPadding,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          mainAxisSize: MainAxisSize.min,
          children: [
            if (isFinisher)
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 3),
                child: Icon(
                  isFifty
                      ? Icons.local_fire_department_rounded
                      : Icons.check_circle_rounded,
                  size: fontSize + 1,
                  color: LoungeTokens.accent,
                ),
              ),
            Text(
              text,
              style: TextStyle(
                color: isFinisher
                    ? LoungeTokens.accent
                    : LoungeTokens.textPrimary,
                fontSize: fontSize,
                fontWeight: isFinisher ? FontWeight.w800 : FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      );
    }

    final last = records.last;
    final firstRecorded = records.first.round;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          strings.roundByRound,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: muted,
            fontSize: compact ? 11 : 12,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.6,
          ),
        ),
        SizedBox(height: compact ? 4 : 6),
        Table(
          key: const ValueKey('match-over-round-breakdown'),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,
          columnWidths: const {0: IntrinsicColumnWidth()},
          border: TableBorder(
            horizontalInside: BorderSide(
              color: LoungeTokens.lineSoft.withValues(alpha: 0.5),
            ),
          ),
          children: [
            TableRow(
              children: [
                headerCell('', align: TextAlign.start),
                for (final seat in seats) headerCell(strings.seatLabel(seat)),
              ],
            ),
            for (final record in records)
              TableRow(
                key: ValueKey('match-over-round-${record.round}'),
                children: [
                  Padding(
                    padding: cellPadding,
                    child: Text(
                      record.outcome == RoundOutcomeType.draw
                          ? '${strings.roundShort(record.round)} · '
                                '${strings.roundDrawShort}'
                          : strings.roundShort(record.round),
                      style: TextStyle(
                        color: muted,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  for (final seat in seats) pointsCell(record, seat),
                ],
              ),
            TableRow(
              decoration: BoxDecoration(
                color: LoungeTokens.textPrimary.withValues(alpha: 0.05),
              ),
              children: [
                headerCell(strings.matchTotal, align: TextAlign.start),
                for (final seat in seats)
                  Padding(
                    padding: cellPadding,
                    child: Text(
                      '${last.totals[seat] ?? 0}',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: LoungeTokens.textPrimary,
                        fontSize: fontSize,
                        fontWeight: FontWeight.w800,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ),
        if (firstRecorded > 1) ...[
          SizedBox(height: compact ? 4 : 6),
          Text(
            strings.earlierRoundsNotRecorded(firstRecorded),
            textAlign: TextAlign.center,
            style: TextStyle(color: muted, fontSize: compact ? 10 : 11),
          ),
        ],
      ],
    );
  }

  static String _signed(int points) => points > 0 ? '+$points' : '$points';
}
