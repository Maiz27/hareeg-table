import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/l10n/opponent_names.dart';

const _cpuSeats = [PlayerSeat.east, PlayerSeat.north, PlayerSeat.west];

void main() {
  test('every match seats three different opponents', () {
    final seen = <String>{};
    for (var seed = 0; seed < 500; seed += 1) {
      final names = {
        for (final seat in _cpuSeats) OpponentNames(seed).nameFor(seat)!.english,
      };
      expect(names, hasLength(3), reason: 'seed $seed');
      seen.addAll(names);
    }
    expect(seen, hasLength(opponentNamePool.length));
  });

  test('a seed always gives the same names', () {
    // Pinned: names are never stored, so a different answer here renames the
    // opponents of every match already played.
    List<String> names(int seed) => [
      for (final seat in _cpuSeats) OpponentNames(seed).nameFor(seat)!.english,
    ];
    expect(names(7), ['Khalid', 'Mona', 'Huda']);
    expect(names(4294967295), ['Hassan', 'Amna', 'Huda']);
  });

  test('the human, and a match without a seed, have no name', () {
    expect(const OpponentNames(7).nameFor(PlayerSeat.south), isNull);
    for (final strings in [AppStrings.english, AppStrings.arabic]) {
      final unnamed = strings.withOpponents(OpponentNames.none);
      expect(unnamed, strings);
      expect(unnamed.seatLabel(PlayerSeat.north), strings.cpuNorth);
      expect(unnamed.seatLabelWithPosition(PlayerSeat.north), strings.cpuNorth);
      expect(
        strings
            .withOpponents(const OpponentNames(7))
            .seatLabel(PlayerSeat.south),
        strings.humanSeat,
      );
    }
  });

  test('sentences use the name, and screen readers also get the seat', () {
    const names = OpponentNames(7);
    final north = names.nameFor(PlayerSeat.north)!;
    final en = AppStrings.english.withOpponents(names);
    final ar = AppStrings.arabic.withOpponents(names);

    expect(en.playerWinsMatch(PlayerSeat.north), contains(north.english));
    expect(ar.playerWinsMatch(PlayerSeat.north), contains(north.arabic));
    expect(
      en.roundToPlay(2, PlayerSeat.north),
      'Round 2, ${north.english} to play',
    );
    expect(en.roundToPlay(2, PlayerSeat.south), 'Round 2, you to play');
    expect(
      en.seatLabelWithPosition(PlayerSeat.north),
      '${north.english} (North)',
    );
    expect(
      ar.seatLabelWithPosition(PlayerSeat.north),
      '${north.arabic} (شمال)',
    );
  });

  test('Arabic sentences about a named player do not use a masculine verb', () {
    // Half the names are women's. These verbs led the old templates.
    final ar = AppStrings.arabic.withOpponents(const OpponentNames(7));
    const seat = PlayerSeat.north;
    const card = CardIdentity(rank: CardRank.nine, suit: CardSuit.clubs);
    final masculine = RegExp(
      '(^| )(فاز|أنهى|أعلن|رفع|يلتقط|يجمعه|يحمل|رمى|أنزل|أضاف|عليه|يُقصيه|خرج)( |\$|\\.)',
    );
    for (final line in [
      ar.playerWinsMatch(seat),
      ar.matchWinnerHeadline(seat),
      ar.playerFinished(seat),
      ar.playerHitFifty(seat),
      ar.jokerDeclaredBySeat(seat, card),
      ar.seatTookDiscard(seat, card),
      ar.eliminatedInRound(3),
      ar.coachAvoidCollectingSuffix(
        card: card,
        opponent: seat,
        suit: CardSuit.clubs,
      ),
      ar.coachFiftyHoldTargetBody(opponent: seat, score: 20),
      ar.coachScoreTargetBody(opponent: seat, score: 20),
      ar.coachOpponentCloseBody(opponent: seat, count: 2),
      ar.coachBenchmarkBody(owner: seat, requirement: 60),
      ar.replayActionLine(seat, ar.replayActionDiscard('x')),
      ar.replayInsightCollectingTell(seat, 'x'),
      ar.replayInsightOpponentOpened(seat),
      ar.replayEvidenceHandCount(seat, 3),
    ]) {
      expect(line, isNot(matches(masculine)));
    }
  });
}
