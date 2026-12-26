import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/data/persistence/learning_progress_repository.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/ui/core/cards/showcase_card_fan.dart';
import 'package:hareeg_table/ui/core/theme/lounge_tokens.dart';
import 'package:hareeg_table/ui/features/game_table/views/game_table_screen.dart';
import 'package:hareeg_table/ui/features/learning/practice/finish_fifty_practice_pack.dart';
import 'package:hareeg_table/ui/features/learning/practice/practice_session.dart';

import '../../../support/practice_widget_harness.dart';
import '../../../support/test_fixtures.dart';
import '../../../support/tooltip_finder.dart';

void main() {
  ShowcaseCardFan.disableLoopingMotionForTesting = true;

  testWidgets('checklist launches the turn-rhythm lesson on the real table', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();

    await openLesson(tester, 'turn-rhythm');

    // The lesson is the real table surface in practice mode.
    expect(find.byType(GameTableScreen), findsOneWidget);
    expect(find.byKey(const ValueKey('practice-step-banner')), findsOneWidget);
    expect(
      find.text('Your turn starts with a card: draw one from the stock.'),
      findsOneWidget,
    );
    // Match chrome is hidden; the exit shortcut takes the score slot.
    expect(find.tooltip('Scores'), findsNothing);
    expect(find.byKey(const ValueKey('practice-exit')), findsOneWidget);
  });

  testWidgets('completing the lesson with real gestures persists progress', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'turn-rhythm');

    // Step 1: draw by tapping the stock pile, exactly like a real match.
    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    expect(find.text('Card drawn — it joined your hand.'), findsOneWidget);
    expect(
      find.text(
        'Now end your turn: pick a card you do not need and discard it.',
      ),
      findsOneWidget,
    );

    // Step 2: drag a hand card onto the discard pile.
    await dragToDiscard(tester, CardRank.three, CardSuit.clubs);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('turn-rhythm'),
      PracticeLessonStatus.completed,
    );

    await tester.tap(find.text('Back to practice'));
    await tester.pumpAndSettle();
    await scrollChecklistToTop(tester);

    expect(find.text('1 of 26 completed'), findsOneWidget);
    // turn-rhythm now sits below the Fundamentals pack; scroll its tile in to
    // confirm it reads as completed.
    final completedTile = find.byKey(
      const ValueKey('practice-lesson-tile-turn-rhythm'),
    );
    await tester.scrollUntilVisible(completedTile, 150);
    expect(
      find.descendant(of: completedTile, matching: find.text('Completed')),
      findsOneWidget,
    );
  });

  testWidgets('replay restarts the lesson in place on a fresh board', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'turn-rhythm');

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();
    await dragToDiscard(tester, CardRank.three, CardSuit.clubs);
    expect(find.text('Lesson complete!'), findsOneWidget);

    // Replay shares a row with Next as an icon-only button.
    await tester.tap(find.tooltip('Replay lesson'));
    await tester.pumpAndSettle();

    // In-place restart: the same table route, fresh board, step 1 again.
    expect(find.byType(GameTableScreen), findsOneWidget);
    expect(
      find.text('Your turn starts with a card: draw one from the stock.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Three of Clubs'), findsOneWidget);
  });

  testWidgets('completion overlay chains into the next lesson in the pack', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'turn-rhythm');

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();
    await dragToDiscard(tester, CardRank.three, CardSuit.clubs);
    expect(find.text('Lesson complete!'), findsOneWidget);

    // First-meld is the next scripted lesson in the core turn pack.
    await tester.tap(find.text('Next lesson'));
    await tester.pumpAndSettle();

    // In-place swap: same table route, the next lesson's board and step 1.
    expect(find.byType(GameTableScreen), findsOneWidget);
    expect(
      find.text('Your turn starts with a card: draw one from the stock.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Ace of Hearts'), findsOneWidget);
    expect(
      learning.progress.statusFor('turn-rhythm'),
      PracticeLessonStatus.completed,
    );
    expect(
      learning.progress.statusFor('first-meld'),
      PracticeLessonStatus.notStarted,
    );
  });

  testWidgets('off-script affordances stay dark during a step', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'turn-rhythm');

    // Step 1 allows only the stock draw. Discarding a hand card is a legal
    // engine action, but the step gate must keep the drop target dark.
    await dragToDiscard(tester, CardRank.three, CardSuit.clubs);

    expect(
      find.text('Your turn starts with a card: draw one from the stock.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Three of Clubs'), findsOneWidget);
    expect(
      learning.progress.statusFor('turn-rhythm'),
      PracticeLessonStatus.notStarted,
    );
  });

  testWidgets('exiting practice never touches the saved match', (tester) async {
    final savedMatch = snapshotWithSouthHand(const []);
    final matches = MemoryMatchRepository(saved: savedMatch);
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning, matches: matches));
    await tester.pumpAndSettle();
    await openLesson(tester, 'turn-rhythm');

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    // Leave mid-lesson through the practice exit shortcut.
    await tester.tap(find.byKey(const ValueKey('practice-exit')));
    await tester.pumpAndSettle();
    await scrollChecklistToTop(tester);

    expect(find.text('0 of 26 completed'), findsOneWidget);
    expect(matches.saved, same(savedMatch));
    expect(
      learning.progress.statusFor('turn-rhythm'),
      PracticeLessonStatus.notStarted,
    );
  });

  testWidgets('first-meld lesson: draw, open with the heart run, discard', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'first-meld');

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('9 through ace is one run worth 59'),
      findsOneWidget,
    );

    // The step rings exactly the run it teaches, in the coach's visual
    // language; fillers stay unringed.
    expect(ringedCard(CardRank.nine, CardSuit.hearts), findsOneWidget);
    expect(ringedCard(CardRank.ace, CardSuit.hearts), findsOneWidget);
    expect(ringedCard(CardRank.two, CardSuit.clubs), findsNothing);

    // Wrong split: K-Q-J alone is a legal run, so it stages — and the undo
    // pill (always offered in practice) takes it back instead of stranding
    // the lesson.
    final kingInHand = find.byKey(
      ValueKey(
        'south-hand-drag-'
        '${HareegCard.standard(rank: CardRank.king, suit: CardSuit.hearts, deckIndex: 0).id}',
      ),
    );
    await toggleHandCard(tester, CardRank.king, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.queen, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.jack, CardSuit.hearts);
    await playSelectedMeld(tester);
    expect(kingInHand, findsNothing, reason: 'the partial run is staged');
    // The banner reacts to the stall instead of repeating the prompt, and
    // the reaction persists until the situation changes.
    final reaction = find.text(
      'Staged — but only the full six-heart run reaches 51. The undo pill '
      'takes it back; then play all six.',
    );
    expect(reaction, findsOneWidget);
    await tester.tap(find.tooltip('Take Back Melds'));
    await tester.pumpAndSettle();
    expect(kingInHand, findsOneWidget, reason: 'the undo restores the hand');
    expect(reaction, findsNothing, reason: 'the take-back resolves it');

    // A selection with an extra card is not an exact meld: no play offer.
    await toggleHandCard(tester, CardRank.nine, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.ten, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.jack, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.queen, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.king, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.ace, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.two, CardSuit.clubs);
    expect(find.tooltip('Play selected meld'), findsNothing);

    // Dropping the extra restores the exact run and the offer lights up.
    await toggleHandCard(tester, CardRank.two, CardSuit.clubs);
    await playSelectedMeld(tester);
    expect(
      find.text('Finish the turn: discard a card you do not need.'),
      findsOneWidget,
    );

    await dragToDiscard(tester, CardRank.two, CardSuit.clubs);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('first-meld'),
      PracticeLessonStatus.completed,
    );

    await tester.tap(find.text('Back to practice'));
    await tester.pumpAndSettle();
    await scrollChecklistToTop(tester);
    expect(find.text('1 of 26 completed'), findsOneWidget);
  });

  testWidgets('discard-opening lesson: take the eight, open with both sets', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'discard-opening');

    // The board opens on west's turn with an empty pile; the step banner
    // waits while west visibly draws and throws the eight.
    expect(find.byKey(const ValueKey('practice-step-banner')), findsNothing);
    await pumpThroughIntro(tester);
    expect(find.bySemanticsLabel('Eight of Diamonds'), findsOneWidget);

    // Stepwise rings: the pile's eight and the pair it completes — the
    // queens stay dark until their own step.
    expect(ringedCard(CardRank.eight, CardSuit.diamonds), findsOneWidget);
    expect(ringedCard(CardRank.eight, CardSuit.clubs), findsOneWidget);
    expect(ringedCard(CardRank.queen, CardSuit.spades), findsNothing);

    // Step 1: take the eight by tapping the pile, like a real match.
    await tapDiscardPile(tester);
    expect(
      find.text(
        'The taken eight must be used before your turn ends: '
        'meld the three eights.',
      ),
      findsOneWidget,
    );

    // Step 2: the eights stage at 24. The pending eight renders on the pile
    // and in the hand; the hand-key helper always hits the hand copy.
    await toggleHandCard(tester, CardRank.eight, CardSuit.clubs);
    await toggleHandCard(tester, CardRank.eight, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.eight, CardSuit.diamonds);
    await playSelectedMeld(tester);

    // Step 3: now the queens ring and push the total to 54.
    expect(
      find.text('Now the queens: 24 + 30 makes 54 and the opening seals.'),
      findsOneWidget,
    );
    expect(ringedCard(CardRank.queen, CardSuit.spades), findsOneWidget);
    await toggleHandCard(tester, CardRank.queen, CardSuit.spades);
    await toggleHandCard(tester, CardRank.queen, CardSuit.diamonds);
    await toggleHandCard(tester, CardRank.queen, CardSuit.hearts);
    await playSelectedMeld(tester);
    expect(find.text('End your turn with a discard.'), findsOneWidget);

    // Step 3: end the turn with a discard.
    await dragToDiscard(tester, CardRank.two, CardSuit.hearts);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('discard-opening'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('bait-discard lesson: the pile stays dark, draw and discard', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'bait-discard');

    // West opens on screen: the lesson starts on west's turn and the melds
    // arrive through the real table flights before the player acts.
    expect(find.byKey(const ValueKey('practice-step-banner')), findsNothing);
    await pumpThroughIntro(tester);

    // West's opening is visible on the table.
    expect(find.bySemanticsLabel('King of Hearts'), findsOneWidget);
    expect(find.bySemanticsLabel('Six of Diamonds'), findsOneWidget);

    // The bait must not ring: the lesson points away from the pile.
    expect(ringedCard(CardRank.seven, CardSuit.hearts), findsNothing);

    // The bait: tapping the pile must do nothing — taking is off-script.
    await tapDiscardPile(tester);
    expect(
      find.textContaining('Leave it and draw from the stock.'),
      findsOneWidget,
    );
    expect(find.bySemanticsLabel('Seven of Spades'), findsOneWidget);

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();
    expect(
      find.text('Bank the patience: end your turn with a discard.'),
      findsOneWidget,
    );

    await dragToDiscard(tester, CardRank.queen, CardSuit.spades);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('bait-discard'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets(
    'opening-51 lesson: draw, stage kings, open with jacks, discard',
    (tester) async {
      final learning = MemoryLearningProgressRepository();
      await tester.pumpWidget(practiceApp(learning: learning));
      await tester.pumpAndSettle();
      await openLesson(tester, 'opening-51');

      await tester.tap(find.tooltip('Draw Stock'));
      await tester.pumpAndSettle();

      // Step 2: the kings stage at 30 — below the 51 benchmark.
      await toggleHandCard(tester, CardRank.king, CardSuit.spades);
      await toggleHandCard(tester, CardRank.king, CardSuit.diamonds);
      await toggleHandCard(tester, CardRank.king, CardSuit.hearts);
      await playSelectedMeld(tester);
      expect(
        find.text('Add the jacks to push the total past 51.'),
        findsOneWidget,
      );

      // Step 3: the jacks push the staged total to 60 and complete the opening.
      await toggleHandCard(tester, CardRank.jack, CardSuit.clubs);
      await toggleHandCard(tester, CardRank.jack, CardSuit.diamonds);
      await toggleHandCard(tester, CardRank.jack, CardSuit.hearts);
      await playSelectedMeld(tester);
      expect(
        find.text('Seal the opening: end your turn with a discard.'),
        findsOneWidget,
      );

      // Step 4: the closing discard.
      await dragToDiscard(tester, CardRank.three, CardSuit.clubs);

      expect(find.text('Lesson complete!'), findsOneWidget);
      expect(
        learning.progress.statusFor('opening-51'),
        PracticeLessonStatus.completed,
      );

      // Opening-51 ends the core turn pack: finishing a pack is a deliberate
      // stopping point, so the overlay offers no continuation.
      expect(find.text('Next lesson'), findsNothing);
    },
  );

  /// Drags a south-hand card onto another seat's placed meld — the cover
  /// and joker-replacement gesture. Targets the meld stack by owner and
  /// index with the same left-edge grip the discard helper uses.
  Future<void> dragToMeld(
    WidgetTester tester,
    CardRank rank,
    CardSuit suit, {
    required String owner,
    required int meldIndex,
  }) async {
    final rect = handCardRect(tester, rank, suit);
    final grip = Offset(rect.left + 6, rect.center.dy);
    final target = tester.getCenter(
      find.byKey(ValueKey('table-meld-$owner-$meldIndex-normal')),
    );
    await tester.dragFrom(grip, target - grip);
    await tester.pumpAndSettle();
  }

  testWidgets('pending-discard lesson: take, hand back, draw, free meld, '
      'and the overlay chains into benchmark-pressure', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'pending-discard');

    // West visibly draws and throws the four; the player starts opened with
    // their prior melds already on the table.
    expect(find.byKey(const ValueKey('practice-step-banner')), findsNothing);
    await pumpThroughIntro(tester);
    expect(find.bySemanticsLabel('Four of Clubs'), findsOneWidget);

    // Step 1 rings the pair the take completes.
    expect(ringedCard(CardRank.four, CardSuit.hearts), findsOneWidget);
    expect(ringedCard(CardRank.two, CardSuit.spades), findsNothing);

    // Take by tapping the pile.
    await tapDiscardPile(tester);
    expect(
      find.textContaining('tapping the pile hands it back'),
      findsOneWidget,
    );

    // Return by tapping the pile again — the taught step move.
    await tapDiscardPile(tester);
    expect(
      find.textContaining('draw from the stock', findRichText: false),
      findsOneWidget,
    );

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();
    expect(find.textContaining('Play your twos'), findsOneWidget);

    // The free six-point meld: legal only because the player is open.
    await toggleHandCard(tester, CardRank.two, CardSuit.spades);
    await toggleHandCard(tester, CardRank.two, CardSuit.diamonds);
    await toggleHandCard(tester, CardRank.two, CardSuit.clubs);
    await playSelectedMeld(tester);
    expect(find.text('End your turn with a discard.'), findsOneWidget);

    await dragToDiscard(tester, CardRank.ace, CardSuit.clubs);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('pending-discard'),
      PracticeLessonStatus.completed,
    );

    // Pack two chains: benchmark-pressure is the next scripted lesson. Its
    // own scripted intro starts immediately, so pump through it before the
    // test ends or its lead-in timer would still be pending.
    await tester.tap(find.text('Next lesson'));
    await tester.pumpAndSettle();
    expect(find.byType(GameTableScreen), findsOneWidget);
    expect(
      learning.progress.statusFor('benchmark-pressure'),
      PracticeLessonStatus.notStarted,
    );
    await pumpThroughIntro(tester);
  });

  testWidgets('benchmark-pressure lesson: west raises the bar on screen; '
      'staging, the taught retract, and the closing discard', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'benchmark-pressure');

    // West's intro opens three melds totalling 75 through the real flights.
    await pumpThroughIntro(tester);
    expect(find.bySemanticsLabel('Ace of Spades'), findsOneWidget);
    expect(find.textContaining('the bar is now 75'), findsOneWidget);

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    // Stage the legal-but-short run.
    expect(ringedCard(CardRank.seven, CardSuit.hearts), findsOneWidget);
    await toggleHandCard(tester, CardRank.seven, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.eight, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.nine, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.ten, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.jack, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.queen, CardSuit.hearts);
    await playSelectedMeld(tester);

    // The retract step: the take-back is the taught move, so the undo pill
    // must advance the lesson instead of holding it as a correction.
    expect(find.textContaining('Take the run back'), findsOneWidget);
    await tester.tap(find.tooltip('Take Back Melds'));
    await tester.pumpAndSettle();
    expect(find.textContaining('End the turn with a discard'), findsOneWidget);
    expect(
      find.bySemanticsLabel('Queen of Hearts'),
      findsOneWidget,
      reason: 'the retract restored the run to the hand',
    );

    await dragToDiscard(tester, CardRank.queen, CardSuit.spades);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('benchmark-pressure'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('sequence-cover lesson: stack the jack and queen on west\'s '
      'run, then fill the eights with the twin diamond', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'sequence-cover');

    await pumpThroughIntro(tester);

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    // The step rings both stacked covers in hand (the run's cards ring on
    // the table side).
    expect(ringedCard(CardRank.jack, CardSuit.diamonds), findsOneWidget);
    expect(ringedCard(CardRank.queen, CardSuit.diamonds), findsOneWidget);

    // West staged the eights first, so the diamond run is meld index 1.
    // One card at a time: the jack lands, the banner reacts and holds for
    // the queen.
    await dragToMeld(
      tester,
      CardRank.jack,
      CardSuit.diamonds,
      owner: 'west',
      meldIndex: 1,
    );
    expect(
      find.textContaining('The queen is its new neighbor'),
      findsOneWidget,
    );
    await dragToMeld(
      tester,
      CardRank.queen,
      CardSuit.diamonds,
      owner: 'west',
      meldIndex: 1,
    );

    // Second target, same turn: the duplicate-deck eight fills the set.
    expect(find.textContaining('Fill the set.'), findsOneWidget);
    final eightRect = tester.getRect(
      find.byKey(const ValueKey('south-hand-drag-deck-1-eight-diamonds')),
    );
    final eightsTarget = tester.getCenter(
      find.byKey(const ValueKey('table-meld-west-0-normal')),
    );
    final grip = Offset(eightRect.left + 6, eightRect.center.dy);
    await tester.dragFrom(grip, eightsTarget - grip);
    await tester.pumpAndSettle();

    expect(find.text('End your turn with a discard.'), findsOneWidget);
    await dragToDiscard(tester, CardRank.ace, CardSuit.clubs);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('sequence-cover'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('set-cover lesson: the club king fills west\'s kings', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'set-cover');

    await pumpThroughIntro(tester);
    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    // Cross-zone highlight groups ring in distinct palette hues: the held
    // cover (group 0 = teal) versus west's target set on the table (group 1).
    // The two must not share a colour, so the relationship reads at a glance.
    final heldRing = ringColorOf(tester, CardRank.king, CardSuit.clubs);
    final targetRing = ringColorOf(tester, CardRank.king, CardSuit.spades);
    expect(heldRing, LoungeTokens.coachRingPalette[0]);
    expect(targetRing, LoungeTokens.coachRingPalette[1]);
    expect(
      heldRing,
      isNot(targetRing),
      reason: 'the held cover and its target meld must ring different colours',
    );

    await dragToMeld(
      tester,
      CardRank.king,
      CardSuit.clubs,
      owner: 'west',
      meldIndex: 1,
    );
    expect(find.text('End your turn with a discard.'), findsOneWidget);

    await dragToDiscard(tester, CardRank.ace, CardSuit.hearts);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('set-cover'),
      PracticeLessonStatus.completed,
    );
  });

  // The hints offer both gestures, so selecting and tapping the meld must
  // advance the step just as the drag does.
  for (final (lessonId, cards, meldIndex, nextPrompt) in [
    (
      'set-cover',
      [(CardRank.king, CardSuit.clubs)],
      1,
      'End your turn with a discard.',
    ),
    (
      'sequence-cover',
      [(CardRank.jack, CardSuit.diamonds), (CardRank.queen, CardSuit.diamonds)],
      1,
      'Fill the set.',
    ),
    (
      'joker-replacement',
      [(CardRank.seven, CardSuit.diamonds)],
      0,
      'bridge the 8 and 10 of hearts',
    ),
  ]) {
    testWidgets('$lessonId lesson: select, then tap west\'s meld', (
      tester,
    ) async {
      await tester.pumpWidget(
        practiceApp(learning: MemoryLearningProgressRepository()),
      );
      await tester.pumpAndSettle();
      await openLesson(tester, lessonId);
      await pumpThroughIntro(tester);
      await tester.tap(find.tooltip('Draw Stock'));
      await tester.pumpAndSettle();

      for (final (rank, suit) in cards) {
        await toggleHandCard(tester, rank, suit);
      }
      await tester.tap(
        find.byKey(ValueKey('table-meld-west-$meldIndex-normal')),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining(nextPrompt), findsOneWidget);
    });
  }

  testWidgets('cover-discard-block lesson: the trapped ten bounces off the '
      'pile; any other card ends the turn', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'cover-discard-block');

    await pumpThroughIntro(tester);
    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    // The trapped cover rings beside the set it would complete — a playtest
    // missed the relationship when only the hand card ringed. Trying to
    // throw it does nothing: the drop target never accepts it.
    expect(ringedCard(CardRank.ten, CardSuit.hearts), findsOneWidget);
    expect(ringedCard(CardRank.ten, CardSuit.spades), findsOneWidget);
    await dragToDiscard(tester, CardRank.ten, CardSuit.hearts);
    expect(find.bySemanticsLabel('Ten of Hearts'), findsOneWidget);
    expect(
      learning.progress.statusFor('cover-discard-block'),
      PracticeLessonStatus.notStarted,
    );

    await dragToDiscard(tester, CardRank.ace, CardSuit.spades);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('cover-discard-block'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('joker-identity lesson: the picker offers both sevens and the '
      'declaration completes the meld', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'joker-identity');

    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    await toggleHandCard(tester, CardRank.seven, CardSuit.clubs);
    await toggleHandCard(tester, CardRank.seven, CardSuit.hearts);
    // The joker has no rank/suit key; toggle it by its drag key directly.
    final jokerRect = tester.getRect(
      find.byKey(const ValueKey('south-hand-drag-deck-0-joker-0')),
    );
    await tester.tapAt(Offset(jokerRect.left + 6, jokerRect.center.dy));
    await tester.pump();
    await tester.tap(find.tooltip('Play selected meld'));
    await tester.pumpAndSettle();

    // The real identity picker: both missing sevens are offered.
    expect(find.byKey(const ValueKey('joker-choice-dialog')), findsOneWidget);
    expect(
      find.byKey(const ValueKey('joker-choice-seven-diamonds')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('joker-choice-seven-spades')),
      findsOneWidget,
    );
    await tester.tap(find.byKey(const ValueKey('joker-choice-seven-diamonds')));
    await tester.pumpAndSettle();

    expect(find.text('End your turn with a discard.'), findsOneWidget);
    await dragToDiscard(tester, CardRank.ace, CardSuit.spades);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('joker-identity'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('joker-replacement lesson: swap the real seven in; the freed '
      'joker bounces off the pile', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'joker-replacement');

    await pumpThroughIntro(tester);
    await tester.tap(find.tooltip('Draw Stock'));
    await tester.pumpAndSettle();

    expect(ringedCard(CardRank.seven, CardSuit.diamonds), findsOneWidget);

    // West melded the sevens (with the joker) first: meld index 0.
    await dragToMeld(
      tester,
      CardRank.seven,
      CardSuit.diamonds,
      owner: 'west',
      meldIndex: 0,
    );
    expect(
      find.textContaining('a joker cannot be thrown away mid-round'),
      findsOneWidget,
    );

    // The freed joker is in hand and blocked as a discard.
    final jokerInHand = find.byKey(
      const ValueKey('south-hand-drag-deck-0-joker-0'),
    );
    expect(jokerInHand, findsOneWidget);
    final jokerRect = tester.getRect(jokerInHand);
    final pileCenter = tester.getCenter(
      find.byKey(const ValueKey('discard-pile-drop-target')),
    );
    final grip = Offset(jokerRect.left + 6, jokerRect.center.dy);
    await tester.dragFrom(grip, pileCenter - grip);
    await tester.pumpAndSettle();
    expect(jokerInHand, findsOneWidget, reason: 'joker discards are blocked');

    // The use branch: bridge the 8 and 10 of hearts with the joker as a
    // nine. The step accepts the meld, reacts, and still waits for the
    // closing discard.
    await toggleHandCard(tester, CardRank.eight, CardSuit.hearts);
    await toggleHandCard(tester, CardRank.ten, CardSuit.hearts);
    final freshJokerRect = tester.getRect(jokerInHand);
    await tester.tapAt(
      Offset(freshJokerRect.left + 6, freshJokerRect.center.dy),
    );
    await tester.pump();
    await tester.tap(find.tooltip('Play selected meld'));
    await tester.pumpAndSettle();
    expect(
      find.textContaining('the joker is a nine of hearts now'),
      findsOneWidget,
    );

    await dragToDiscard(tester, CardRank.king, CardSuit.hearts);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(
      learning.progress.statusFor('joker-replacement'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('final-discard lesson: meld the nines, go out on the last '
      'card, and the completion panel cites the outcome', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'final-discard');

    // Mid-turn endgame board: no draw step, the meld prompt is live and the
    // nines ring while the spare five stays unringed.
    expect(
      find.textContaining('no one wins by simply laying every card'),
      findsOneWidget,
    );
    expect(ringedCard(CardRank.nine, CardSuit.clubs), findsOneWidget);
    expect(ringedCard(CardRank.five, CardSuit.spades), findsNothing);

    await toggleHandCard(tester, CardRank.nine, CardSuit.clubs);
    await toggleHandCard(tester, CardRank.nine, CardSuit.diamonds);
    await toggleHandCard(tester, CardRank.nine, CardSuit.hearts);
    await playSelectedMeld(tester);
    expect(find.textContaining('One card left'), findsOneWidget);

    await dragToDiscard(tester, CardRank.five, CardSuit.spades);

    expect(find.text('Lesson complete!'), findsOneWidget);
    // The script's completion note rides the panel: final-discard owns only
    // its rule (the last card must leave as a discard), no score talk —
    // that beat belongs to normal-finish.
    expect(
      find.textContaining('the last card always leaves as a discard'),
      findsOneWidget,
    );
    expect(
      learning.progress.statusFor('final-discard'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('fifty-scoring lesson: west\'s throw opens the flame ring, the '
      'thrown card itself claims, and the note cites the engine\'s real '
      'scores', (tester) async {
    final clock = PracticeTestClock();
    final session = PracticeSession(
      script: FinishFiftyPracticePack.fiftyScoring(),
      now: clock.now,
    );
    final finished = <String>[];
    await tester.pumpWidget(practiceTable(session, onFinished: finished.add));
    await pumpThroughIntro(tester);

    // West's scripted throw opened the real window on the lesson clock; the
    // thrown five rings on the pile alongside the pair it completes.
    expect(find.byKey(const ValueKey('fifty-cue')), findsOneWidget);
    expect(ringedCard(CardRank.five, CardSuit.diamonds), findsOneWidget);

    // Reading time is free: the practice clock holds the ring at 3.
    clock.advance(const Duration(minutes: 2));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byKey(const ValueKey('fifty-cue')), findsOneWidget);

    // Claiming Fifty is its own deliberate control: tap the cue ring, not the
    // card (tapping the card is a plain pickup). The claim only takes the card —
    // the ring is gone (the proof is untimed) and the proof prompt takes over.
    await tapFiftyCue(tester);
    expect(find.byKey(const ValueKey('fifty-cue')), findsNothing);
    expect(
      find.textContaining('Prove it: meld the three fives'),
      findsOneWidget,
    );

    // Lay the proof down: the fives (claimed 5 of hearts included), then
    // the king out.
    await toggleHandCard(tester, CardRank.five, CardSuit.diamonds);
    await toggleHandCard(tester, CardRank.five, CardSuit.spades);
    await toggleHandCard(tester, CardRank.five, CardSuit.hearts);
    await playSelectedMeld(tester);
    await dragToDiscard(tester, CardRank.king, CardSuit.clubs);

    // The scoring lesson shows its consequence on the REAL score sheet
    // first: claimant -3, discarder's full unopened hand plus 3.
    expect(find.text('Match scores'), findsOneWidget);
    expect(find.text('Lesson complete!'), findsNothing);
    expect(find.text('-3'), findsOneWidget);
    expect(find.text('17'), findsOneWidget);

    // Closing the sheet hands off to the completion overlay, whose note
    // keeps only the rule behind the numbers.
    await tester.tap(find.tooltip('Close'));
    await tester.pumpAndSettle();
    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.textContaining('Fifty pays double-edged'), findsOneWidget);
    expect(finished, ['fifty-scoring']);
  });

  testWidgets('fifty-cover lesson: claim the ten, chain it behind the kept '
      'nine, throw the four', (tester) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'fifty-cover');
    await pumpThroughIntro(tester);

    expect(find.textContaining('West just threw the 10♣'), findsOneWidget);
    expect(ringedCard(CardRank.nine, CardSuit.clubs), findsOneWidget);
    await tapFiftyCue(tester);

    await dragToMeld(
      tester,
      CardRank.nine,
      CardSuit.clubs,
      owner: 'south',
      meldIndex: 0,
    );
    // The claimed ten keeps its pending look in the hand, so the prompt and
    // the ringed run carry this step.
    expect(find.textContaining('lay the 10♣ you claimed'), findsOneWidget);
    await dragToMeld(
      tester,
      CardRank.ten,
      CardSuit.clubs,
      owner: 'south',
      meldIndex: 0,
    );
    await dragToDiscard(tester, CardRank.four, CardSuit.hearts);

    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.textContaining('A Fifty from two cards'), findsOneWidget);
    expect(
      learning.progress.statusFor('fifty-cover'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('the match-win panel opens from the checklist and completes', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    await tester.pumpWidget(practiceApp(learning: learning));
    await tester.pumpAndSettle();
    await openLesson(tester, 'match-win');

    expect(find.text('Out at 31'), findsOneWidget);
    await tester.scrollUntilVisible(
      find.text('Got it'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Got it'));
    await tester.pumpAndSettle();
    expect(
      learning.progress.statusFor('match-win'),
      PracticeLessonStatus.completed,
    );
  });

  testWidgets('fifty-claim lesson: an expiring window (practice hold off) '
      'dead-ends into the missed overlay, and restart lands a fresh board', (
    tester,
  ) async {
    final clock = PracticeTestClock();
    final session = PracticeSession(
      script: FinishFiftyPracticePack.fiftyClaim(pauseTimer: false),
      now: clock.now,
    );
    final finished = <String>[];
    await tester.pumpWidget(practiceTable(session, onFinished: finished.add));
    await pumpThroughIntro(tester);
    expect(find.byKey(const ValueKey('fifty-cue')), findsOneWidget);

    // Sleep past the window and its expiry grace; the next ticker tick
    // notices and hands narration to the missed overlay.
    clock.advance(const Duration(seconds: 45));
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('practice-missed-overlay')),
      findsOneWidget,
    );
    expect(find.textContaining('Fifty waits for no one'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('practice-step-banner')),
      findsNothing,
      reason: 'the missed overlay is the only narrator once the lesson dies',
    );

    // Restart: a fresh in-place session replays the intro and reopens a
    // live window (the restarted run rides the real clock, far from
    // expiry inside a test).
    await tester.tap(find.text('Restart lesson'));
    await pumpThroughIntro(tester);

    expect(find.byKey(const ValueKey('practice-missed-overlay')), findsNothing);
    expect(find.byKey(const ValueKey('fifty-cue')), findsOneWidget);
    expect(
      finished,
      isEmpty,
      reason: 'a dead-ended run never records completion',
    );
  });
}
