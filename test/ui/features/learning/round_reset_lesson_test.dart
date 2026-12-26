import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/data/persistence/learning_progress_repository.dart';
import 'package:hareeg_table/data/persistence/preferences_repository.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/features/game_table/table_session_config.dart';
import 'package:hareeg_table/ui/features/game_table/views/game_table_screen.dart';
import 'package:hareeg_table/ui/features/learning/practice/fundamentals_practice_pack.dart';
import 'package:hareeg_table/ui/features/learning/practice/practice_session.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/practice_widget_harness.dart';
import '../../../support/test_fixtures.dart';

final _panel = find.byKey(const ValueKey('round-reset-panel'));
final _yes = find.byKey(const ValueKey('round-reset-yes'));
final _no = find.byKey(const ValueKey('round-reset-no'));

Future<void> _pumpUntil(WidgetTester tester, Finder target) async {
  for (var i = 0; i < 200 && target.evaluate().isEmpty; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
  expect(target, findsOneWidget);
}

void main() {
  final en = AppStrings.english;

  testWidgets('asking for the reset shows the vote, deals and completes', (
    tester,
  ) async {
    final learning = MemoryLearningProgressRepository();
    final matches = MemoryMatchRepository();
    await tester.pumpWidget(practiceApp(learning: learning, matches: matches));
    await tester.pumpAndSettle();
    await openLesson(tester, 'round-reset');

    expect(find.text(en.practiceRoundResetStep), findsOneWidget);
    expect(find.text(en.roundResetOfferTitle), findsOneWidget);

    // Keeping the hand explains the lesson and leaves the question up.
    await tester.tap(_no);
    await tester.pumpAndSettle();
    expect(find.text(en.practiceRoundResetKept), findsOneWidget);
    expect(_yes, findsOneWidget);

    await tester.tap(_yes);
    final votes = <PlayerSeat>[];
    var passed = false;
    for (var i = 0; i < 200; i++) {
      await tester.pump(const Duration(milliseconds: 100));
      for (final seat in PlayerSeat.values) {
        final shown = find.byKey(ValueKey('round-reset-vote-${seat.name}'));
        if (!votes.contains(seat) && shown.evaluate().isNotEmpty) {
          votes.add(seat);
        }
      }
      passed |= find.text(en.roundResetPassed).evaluate().isNotEmpty;
      if (find.text('Lesson complete!').evaluate().isNotEmpty) break;
    }
    expect(votes, [PlayerSeat.east, PlayerSeat.north, PlayerSeat.west]);
    expect(passed, isTrue);
    expect(find.text('Lesson complete!'), findsOneWidget);
    expect(find.text(en.practiceRoundResetCompletion), findsOneWidget);
    expect(_panel, findsNothing);
    expect(
      learning.progress.statusFor('round-reset'),
      PracticeLessonStatus.completed,
    );
    expect(matches.saved, isNull);
    await tester.pumpAndSettle();
  });

  testWidgets('replaying the lesson asks again on the first hand', (
    tester,
  ) async {
    final session = PracticeSession(
      script: FundamentalsPracticePack.roundReset(),
    );
    Set<String> hand() => {
      for (final card
          in session.script.buildSnapshot().hands[PlayerSeat.south]!)
        card.id,
    };
    final finished = <String>[];
    await tester.pumpWidget(practiceTable(session, onFinished: finished.add));
    await tester.pumpAndSettle();
    await tester.tap(_yes);
    await _pumpUntil(tester, find.text('Lesson complete!'));
    expect(finished, ['round-reset']);
    expect({
      for (final card in session.controller.handFor(PlayerSeat.south)) card.id,
    }, isNot(hand()));

    await tester.tap(find.text(en.practiceReplayLesson));
    await tester.pumpAndSettle();
    expect(_yes, findsOneWidget);
    expect(find.text(en.practiceRoundResetStep), findsOneWidget);
  });

  testWidgets('leaving during the vote is clean', (tester) async {
    final finished = <String>[];
    await tester.pumpWidget(
      practiceTable(
        PracticeSession(script: FundamentalsPracticePack.roundReset()),
        onFinished: finished.add,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(_yes);
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 10));
    expect(tester.takeException(), isNull);
    expect(finished, isEmpty);
  });

  for (final strings in [AppStrings.english, AppStrings.arabic]) {
    for (final size in const [Size(640, 360), Size(844, 390)]) {
      testWidgets('the question fits above the hand at '
          '${size.width.toInt()}x${size.height.toInt()} '
          '(${strings.languageCode})', (tester) async {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        final session = PracticeSession(
          script: FundamentalsPracticePack.roundReset(),
        );
        await tester.pumpWidget(
          MaterialApp(
            builder: (context, child) => AppStringsScope(
              strings: strings,
              child: Directionality(
                textDirection: strings.textDirection,
                child: child!,
              ),
            ),
            home: GameTableScreen(
              setup: session.controller.setup,
              session: TableSessionConfig.practice(session),
              preferences: GamePreferences.defaults(),
              onPreferencesChanged: (_) {},
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        expect(find.text(strings.practiceRoundResetStep), findsOneWidget);
        final panel = tester.getRect(_panel);
        expect(panel.top, greaterThanOrEqualTo(0));
        expect(tester.getRect(_yes).bottom, lessThan(panel.bottom));
        for (final card in session.controller.handFor(PlayerSeat.south)) {
          final rect = tester.getRect(
            find.byKey(ValueKey('south-hand-drag-${card.id}')),
          );
          expect(rect.top, greaterThan(panel.bottom - 1));
        }
      });
    }
  }
}
