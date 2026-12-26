import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/history/match_round_record.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/rules/match_progression_rules.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/match_over_overlay.dart';

void main() {
  MatchRoundRecord record(
    int round,
    RoundOutcomeType outcome,
    PlayerSeat? winner,
    Map<PlayerSeat, int> points,
    Map<PlayerSeat, int> totals,
  ) => MatchRoundRecord(
    round: round,
    outcome: outcome,
    winner: winner,
    points: points,
    totals: totals,
  );

  Future<void> pump(WidgetTester tester, List<MatchRoundRecord> records) async {
    tester.view.physicalSize = const Size(740, 340);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        home: MatchOverOverlay(
          result: const RoundProgressResult(
            type: RoundOutcomeType.normalFinish,
            remainingCardCounts: {},
            winner: PlayerSeat.east,
          ),
          progress: const MatchProgressState(
            scores: {
              PlayerSeat.south: 34,
              PlayerSeat.east: 4,
              PlayerSeat.north: 40,
              PlayerSeat.west: 33,
            },
            activeSeats: [PlayerSeat.east],
            nextStarter: PlayerSeat.east,
            matchWinner: PlayerSeat.east,
          ),
          roundsPlayed: 3,
          eliminatedRound: const {},
          roundRecords: records,
          onRematch: () {},
          onReturnToMenu: () {},
          onExportReport: () {},
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 2));
  }

  testWidgets('the match-over overlay lists every round and the totals', (
    tester,
  ) async {
    await pump(tester, [
      record(
        1,
        RoundOutcomeType.normalFinish,
        PlayerSeat.east,
        {
          PlayerSeat.south: 14,
          PlayerSeat.east: -1,
          PlayerSeat.north: 20,
          PlayerSeat.west: 13,
        },
        {
          PlayerSeat.south: 14,
          PlayerSeat.east: -1,
          PlayerSeat.north: 20,
          PlayerSeat.west: 13,
        },
      ),
      record(
        2,
        RoundOutcomeType.draw,
        null,
        {
          PlayerSeat.south: 0,
          PlayerSeat.east: 0,
          PlayerSeat.north: 0,
          PlayerSeat.west: 0,
        },
        {
          PlayerSeat.south: 14,
          PlayerSeat.east: -1,
          PlayerSeat.north: 20,
          PlayerSeat.west: 13,
        },
      ),
      record(
        3,
        RoundOutcomeType.fiftyFinish,
        PlayerSeat.east,
        {
          PlayerSeat.south: 20,
          PlayerSeat.east: 5,
          PlayerSeat.north: 20,
          PlayerSeat.west: 20,
        },
        {
          PlayerSeat.south: 34,
          PlayerSeat.east: 4,
          PlayerSeat.north: 40,
          PlayerSeat.west: 33,
        },
      ),
    ]);

    expect(
      find.byKey(const ValueKey('match-over-round-breakdown')),
      findsOneWidget,
    );
    expect(find.text('Round by round'), findsOneWidget);
    expect(find.text('R1'), findsOneWidget);
    expect(find.text('R2 · Draw'), findsOneWidget);
    expect(find.text('R3'), findsOneWidget);
    expect(find.text('Total'), findsOneWidget);
    // The Fifty finisher's cell carries the flame; the plain finish a check.
    expect(find.byIcon(Icons.local_fire_department_rounded), findsOneWidget);
    expect(find.byIcon(Icons.check_circle_rounded), findsOneWidget);
    expect(find.text('-1'), findsOneWidget);
    expect(find.textContaining('were not recorded'), findsNothing);

    // Every place shows without scrolling on a landscape phone, and a total
    // reads as a total, not as a change.
    final menu = tester.getRect(
      find.byKey(const ValueKey('match-over-overlay-menu')),
    );
    final last = tester.getRect(
      find.byKey(const ValueKey('match-over-standing-north')),
    );
    expect(last.bottom, lessThanOrEqualTo(menu.top));
    expect(find.text('+40'), findsNothing);
  });

  testWidgets('a resumed older save says its first rounds were not recorded', (
    tester,
  ) async {
    await pump(tester, [
      record(
        3,
        RoundOutcomeType.normalFinish,
        PlayerSeat.east,
        {
          PlayerSeat.south: 20,
          PlayerSeat.east: -1,
          PlayerSeat.north: 20,
          PlayerSeat.west: 20,
        },
        {
          PlayerSeat.south: 34,
          PlayerSeat.east: 4,
          PlayerSeat.north: 40,
          PlayerSeat.west: 33,
        },
      ),
    ]);

    expect(
      find.text('Rounds before round 3 were not recorded.'),
      findsOneWidget,
    );
  });
}
