import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_strings.dart';
import '../../../core/motion/motion_speed.dart';
import '../../../core/theme/lounge_tokens.dart';
import '../coach/coach_hint.dart';

/// Renders the active coaching [CoachHint] over the table.
///
/// Two presentations, both anchored to the hint's zone rather than to a
/// specific card (the coach highlight ring does the precise pointing):
///
/// - [CoachIntensity.quiet]: a compact callout docked in the relevant zone
///   (above the hand, or below the chrome for discard hints).
/// - [CoachIntensity.popIn]: an urgent finish/Fifty banner that scales into
///   the top of the table. Finish uses the accent, Fifty the reserved Fifty heat.
///
/// The overlay is entirely pointer-transparent ([IgnorePointer]): the coach
/// must never intercept a tap, drag, or long-press meant for the table, so it
/// purely decorates. Hints clear on their own when the situation changes (the
/// player acts, the turn passes) or when the "Coaching tips" toggle is off.
/// Place it as a direct child of the table body [Stack].
class CoachOverlay extends StatelessWidget {
  /// Creates a coach overlay.
  const CoachOverlay({
    super.key,
    required this.hint,
    required this.highContrast,
    this.stageHint,
  });

  /// Hint to present.
  final CoachHint hint;

  /// Optional once-per-round stage note rendered as a compact second row
  /// under the primary hint (game-stage teaching: thin stock, score
  /// pressure, an opponent nearly done). Suppressed during urgent pop-ins so
  /// the win/Fifty moment stays clean.
  final CoachHint? stageHint;

  /// Whether high-contrast card cues are enabled (strengthens the panel).
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final strings = context.strings;
    final motion = MotionScope.of(context);
    final accent = _accentColor(hint.accent);
    final isPopIn = hint.intensity == CoachIntensity.popIn;
    final note = isPopIn ? null : stageHint;

    final callout = _CoachCallout(
      hint: hint,
      stageHint: note,
      strings: strings,
      accent: accent,
      highContrast: highContrast,
    );

    // Re-run the entrance whenever the situation (situationKey) changes.
    final animated = TweenAnimationBuilder<double>(
      key: ValueKey(
        'coach-anim-${hint.situationKey}#${note?.situationKey ?? ''}',
      ),
      tween: Tween(begin: 0, end: 1),
      duration: motion.scale(LoungeTokens.motionQuick),
      curve: motion.curve(Curves.easeOutCubic),
      builder: (context, t, child) {
        final dy = isPopIn ? (1 - t) * -10.0 : (1 - t) * 8.0;
        final scale = isPopIn ? 0.94 + 0.06 * t : 1.0;
        return Opacity(
          opacity: t.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(0, dy),
            child: Transform.scale(scale: scale, child: child),
          ),
        );
      },
      child: callout,
    );

    return Positioned.fill(
      child: IgnorePointer(
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final compact = isCompactTable(constraints.biggest);
              final side = _sideInset(constraints.biggest);
              // Where there is room, dock as a card in the top-start corner
              // (the HUD capsule owns the other one), stopping short of the
              // north seat (rail centred, seat plate on its far side), so the
              // coach no longer hides whose turn it is (design contract 7.4).
              // The full-width strip below stays the fallback for narrow
              // tables.
              final dockedStart = dockedStartFor(constraints.biggest);
              final dockedWidth =
                  constraints.maxWidth / 2 - _northSeatClearance - dockedStart;
              if (dockedWidth >= _minDockedWidth) {
                return Align(
                  alignment: AlignmentDirectional.topStart,
                  child: Padding(
                    key: const ValueKey('coach-overlay-insets'),
                    padding: EdgeInsetsDirectional.only(
                      start: dockedStart,
                      top: dockedTopFor(constraints.biggest),
                    ),
                    child: SizedBox(
                      width: math.min(dockedWidth, maxDockedWidth),
                      child: animated,
                    ),
                  ),
                );
              }
              // A slim full-width strip pinned to the very top, riding over
              // the north hand rail (face-down CPU cards the player never
              // touches). This is the one band clear of the central discard,
              // the table-meld lanes, and the player's hand; the coach ring on
              // the referenced cards does the precise pointing. Side insets
              // clear the top-corner score / pause buttons.
              return Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  key: const ValueKey('coach-overlay-insets'),
                  padding: EdgeInsets.only(
                    left: side,
                    right: side,
                    top: compact ? 4 : 8,
                  ),
                  child: SizedBox(width: double.infinity, child: animated),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  /// Whether a table of [size] lays out at its compact card sizes — the
  /// playfield's own cut-off.
  static bool isCompactTable(Size size) =>
      size.height <= 360 || size.width <= 700;

  /// The side inset of the full-width fallback strip.
  ///
  /// A FRACTION of the width, not a constant. A fixed 54 clears the corner
  /// buttons on a wide table and eats a narrow one alive: the web build lays
  /// the table out in a canvas of fixed height 430, so the docked 390x844
  /// sandbox is only ~199 logical pixels across. 54 a side left the callout's
  /// text column 6.7 pixels and Flutter raised "A RenderFlex overflowed by 37
  /// pixels on the right" on every coach hint there. The fraction keeps the
  /// same clearance at the sizes that already worked -- 0.14 of 700 is 98,
  /// past the 66 it would have used -- so this only takes effect where the
  /// old value did not fit.
  static double _sideInset(Size size) {
    final base = isCompactTable(size) ? 54.0 : 66.0;
    return math.min(base, size.width * 0.14);
  }

  /// Start inset of the card docked in the top-start corner of a table of
  /// [size]. It clears the west seat plate, which sits in the rail column at
  /// the table's start edge.
  ///
  /// Shared with the replay viewer's card, which docks in the same corner.
  static double dockedStartFor(Size size) =>
      math.max(_sideInset(size), isCompactTable(size) ? 64.0 : 80.0);

  /// Top inset of the docked card on a table of [size].
  static double dockedTopFor(Size size) => isCompactTable(size) ? 4 : 8;

  /// Half-width of the north rail plus breathing room, measured from the
  /// table's centre line.
  static const _northSeatClearance = 112.0;

  /// Narrowest docked card that still reads in two or three lines.
  static const _minDockedWidth = 200.0;

  /// Widest docked card; beyond this the line length gets uncomfortable.
  static const maxDockedWidth = 360.0;

  static Color _accentColor(CoachAccent accent) {
    return switch (accent) {
      CoachAccent.coach => LoungeTokens.coachHighlight,
      // Sand for a finish, ember for Fifty: the two banners share no hue.
      CoachAccent.finish => LoungeTokens.stateSelected,
      CoachAccent.fifty => LoungeTokens.fiftyHeat,
    };
  }
}

class _CoachCallout extends StatelessWidget {
  const _CoachCallout({
    required this.hint,
    required this.stageHint,
    required this.strings,
    required this.accent,
    required this.highContrast,
  });

  final CoachHint hint;
  final CoachHint? stageHint;
  final AppStrings strings;
  final Color accent;
  final bool highContrast;

  @override
  Widget build(BuildContext context) {
    final isPopIn = hint.intensity == CoachIntensity.popIn;
    final panelColor = LoungeTokens.panel.withValues(
      alpha: highContrast ? 0.97 : 0.92,
    );
    final note = stageHint;

    final content = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisSize: MainAxisSize.min,
      children: [
        _AccentIcon(icon: hint.icon, accent: accent, large: isPopIn),
        const SizedBox(width: LoungeTokens.space3),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Row(
                children: [
                  // Flexible, like the title beside it. This is the child that
                  // actually overflowed: the title could already ellipsize, so
                  // when the row ran out of room the fixed-width eyebrow was
                  // the one with nowhere to go. Loose fit means it still draws
                  // at its natural size wherever there is space, so nothing
                  // changes on a table that already fitted.
                  Flexible(
                    child: Text(
                      strings.coachLabel.toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: accent,
                        fontSize: 9,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: LoungeTokens.space2),
                  Flexible(
                    child: Text(
                      hint.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: LoungeTokens.textPrimary,
                        fontSize: isPopIn ? 16 : 14.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.2,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 2),
              // Up to four lines: the docked card is narrower than the old
              // full-width strip, and a clipped hint is worse than a taller
              // card.
              Text(
                hint.body,
                maxLines: 4,
                overflow: TextOverflow.ellipsis,
                style: LoungeTokens.bodyMuted.copyWith(height: 1.35),
              ),
              if (note != null) ...[
                const SizedBox(height: 3),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1),
                      child: Icon(
                        note.icon,
                        color: LoungeTokens.accent.withValues(alpha: 0.9),
                        size: 12,
                      ),
                    ),
                    const SizedBox(width: LoungeTokens.space2),
                    Expanded(
                      child: Text(
                        note.body,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: LoungeTokens.bodyMuted.copyWith(
                          fontSize: 11,
                          color: LoungeTokens.accent.withValues(alpha: 0.92),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );

    final panel = DecoratedBox(
      decoration: BoxDecoration(
        color: panelColor,
        borderRadius: BorderRadius.circular(LoungeTokens.radiusPanel),
        border: Border.all(color: accent.withValues(alpha: 0.55), width: 1.2),
        boxShadow: [
          BoxShadow(
            color: accent.withValues(alpha: isPopIn ? 0.30 : 0.16),
            blurRadius: isPopIn ? 26 : 16,
            spreadRadius: isPopIn ? 1 : 0,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: LoungeTokens.space4,
          vertical: LoungeTokens.space2,
        ),
        child: content,
      ),
    );

    return Semantics(
      liveRegion: true,
      label: [
        '${strings.coachLabel}. ${hint.title}. ${hint.body}',
        if (note != null) '${note.title}. ${note.body}',
      ].join(' '),
      child: panel,
    );
  }
}

class _AccentIcon extends StatelessWidget {
  const _AccentIcon({
    required this.icon,
    required this.accent,
    required this.large,
  });

  final IconData icon;
  final Color accent;
  final bool large;

  @override
  Widget build(BuildContext context) {
    final dimension = large ? 40.0 : 34.0;
    return Container(
      width: dimension,
      height: dimension,
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.16),
        shape: BoxShape.circle,
        border: Border.all(color: accent.withValues(alpha: 0.5)),
      ),
      alignment: Alignment.center,
      child: Icon(icon, color: accent, size: large ? 22 : 18),
    );
  }
}
