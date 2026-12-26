import '../../../../domain/classic_hareeg/game/classic_hareeg_round.dart';
import '../../../../domain/classic_hareeg/models/player_seat.dart';
import '../../../../domain/classic_hareeg/models/playing_card.dart';
import 'practice_board.dart';
import 'practice_board_grammar.dart';
import 'practice_lesson_script.dart';

/// The Fundamentals lesson that needs a table; the others are reading panels.
abstract final class FundamentalsPracticePack {
  /// `round-reset`: ask for a new deal, watch the vote, get new cards.
  ///
  /// The real table runs all of it. East starts, so the player sees the table
  /// wait for them. East and West hold nothing that melds and agree; North can
  /// open at once and refuses, so the reset passes with two votes of three.
  static PracticeLessonScript roundReset() {
    final pairs = [
      for (var deck = 0; deck < 2; deck++) ...[
        PracticeBoard.card(CardRank.four, CardSuit.clubs, deckIndex: deck),
        PracticeBoard.card(CardRank.nine, CardSuit.hearts, deckIndex: deck),
        PracticeBoard.card(CardRank.king, CardSuit.spades, deckIndex: deck),
        PracticeBoard.card(CardRank.seven, CardSuit.diamonds, deckIndex: deck),
      ],
    ];
    return PracticeLessonScript(
      lessonId: 'round-reset',
      buildSnapshot: () => PracticeBoard.build(
        southHand: [
          ...pairs,
          // Fillers: no meld.
          PracticeBoard.card(CardRank.two, CardSuit.hearts),
          PracticeBoard.card(CardRank.jack, CardSuit.clubs),
          PracticeBoard.card(CardRank.five, CardSuit.spades),
          PracticeBoard.card(CardRank.ace, CardSuit.diamonds),
          PracticeBoard.card(CardRank.ten, CardSuit.diamonds),
          PracticeBoard.card(CardRank.eight, CardSuit.spades),
        ],
        cpuSeedCards: {
          PlayerSeat.east: [
            PracticeBoard.card(CardRank.two, CardSuit.clubs),
            PracticeBoard.card(CardRank.four, CardSuit.diamonds),
            PracticeBoard.card(CardRank.six, CardSuit.diamonds),
            PracticeBoard.card(CardRank.nine, CardSuit.spades),
            PracticeBoard.card(CardRank.king, CardSuit.hearts),
            PracticeBoard.card(CardRank.four, CardSuit.hearts),
            PracticeBoard.card(CardRank.queen, CardSuit.clubs),
            PracticeBoard.card(CardRank.seven, CardSuit.clubs),
            PracticeBoard.card(CardRank.jack, CardSuit.diamonds),
            PracticeBoard.card(CardRank.three, CardSuit.spades),
            PracticeBoard.card(CardRank.eight, CardSuit.hearts),
            PracticeBoard.card(CardRank.ten, CardSuit.clubs),
            PracticeBoard.card(CardRank.ace, CardSuit.spades),
            PracticeBoard.card(CardRank.six, CardSuit.hearts),
            PracticeBoard.card(CardRank.five, CardSuit.spades, deckIndex: 1),
          ],
          PlayerSeat.north: [
            PracticeBoard.card(CardRank.ten, CardSuit.hearts),
            PracticeBoard.card(CardRank.jack, CardSuit.hearts),
            PracticeBoard.card(CardRank.queen, CardSuit.hearts),
            PracticeBoard.card(CardRank.king, CardSuit.clubs),
            PracticeBoard.card(CardRank.king, CardSuit.diamonds),
            PracticeBoard.card(CardRank.king, CardSuit.hearts, deckIndex: 1),
            PracticeBoard.card(CardRank.five, CardSuit.clubs),
            PracticeBoard.card(CardRank.six, CardSuit.clubs),
            PracticeBoard.card(CardRank.seven, CardSuit.clubs, deckIndex: 1),
            PracticeBoard.card(CardRank.two, CardSuit.diamonds),
            PracticeBoard.card(CardRank.three, CardSuit.diamonds),
            PracticeBoard.card(CardRank.eight, CardSuit.spades, deckIndex: 1),
            PracticeBoard.card(CardRank.nine, CardSuit.spades, deckIndex: 1),
            PracticeBoard.card(CardRank.four, CardSuit.hearts, deckIndex: 1),
          ],
          PlayerSeat.west: [
            PracticeBoard.card(CardRank.two, CardSuit.clubs, deckIndex: 1),
            PracticeBoard.card(CardRank.four, CardSuit.diamonds, deckIndex: 1),
            PracticeBoard.card(CardRank.six, CardSuit.diamonds, deckIndex: 1),
            PracticeBoard.card(CardRank.nine, CardSuit.diamonds),
            PracticeBoard.card(CardRank.three, CardSuit.hearts),
            PracticeBoard.card(CardRank.five, CardSuit.hearts),
            PracticeBoard.card(CardRank.queen, CardSuit.clubs, deckIndex: 1),
            PracticeBoard.card(CardRank.eight, CardSuit.clubs),
            PracticeBoard.card(CardRank.jack, CardSuit.spades),
            PracticeBoard.card(CardRank.three, CardSuit.spades, deckIndex: 1),
            PracticeBoard.card(CardRank.king, CardSuit.clubs, deckIndex: 1),
            PracticeBoard.card(CardRank.ten, CardSuit.spades),
            PracticeBoard.card(CardRank.ace, CardSuit.spades, deckIndex: 1),
            PracticeBoard.card(CardRank.seven, CardSuit.spades),
          ],
        },
        currentSeat: PlayerSeat.east,
        // The starter holds 15 cards and opens the round with a throw.
        turnPhase: TurnPhase.action,
      ),
      boardAuditSpec: const PracticeBoardAuditSpec(
        handAndTableSeats: {
          PlayerSeat.south,
          PlayerSeat.east,
          PlayerSeat.north,
          PlayerSeat.west,
        },
        extraCardsInHand: {PlayerSeat.east: 1},
      ),
      // The duplicates are the lesson, and nothing in the hand melds.
      taughtMelds: const [],
      steps: [
        PracticeStep.roundReset(
          prompt: (s) => s.practiceRoundResetStep,
          holdNote: (s) => s.practiceRoundResetKept,
          highlightCardIds: PracticeBoard.idsOf(pairs),
        ),
      ],
      completionNote: (s, _) => s.practiceRoundResetCompletion,
    );
  }
}
