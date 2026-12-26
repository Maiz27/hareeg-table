import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/data/persistence/preferences_repository.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/history/match_checkpoint.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/features/game_table/table_session_config.dart';
import 'package:hareeg_table/ui/features/game_table/views/game_table_screen.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/round_reset_panel.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/table_hud_capsule.dart';
import 'package:material_ui/material_ui.dart';

import '../../../scenario/classic_hareeg_scenario.dart';
import '../../../support/test_fixtures.dart';

const _c = CardSuit.clubs;
const _d = CardSuit.diamonds;
const _h = CardSuit.hearts;
const _s = CardSuit.spades;

HareegCard _card(CardRank rank, CardSuit suit, [int deck = 0]) =>
    HareegCard.standard(rank: rank, suit: suit, deckIndex: deck);

/// Four duplicate pairs and nothing that melds: may ask, and always agrees.
final _duplicates = [
  for (var deck = 0; deck < 2; deck++) ...[
    _card(CardRank.two, _c, deck),
    _card(CardRank.six, _d, deck),
    _card(CardRank.nine, _s, deck),
    _card(CardRank.king, _h, deck),
  ],
  _card(CardRank.four, _h),
  _card(CardRank.queen, _c),
  _card(CardRank.seven, _c),
  _card(CardRank.jack, _d),
  _card(CardRank.three, _s),
  _card(CardRank.eight, _h),
];

/// No duplicates and nothing that melds: may not ask, but agrees.
final _weak = [
  _card(CardRank.two, _c),
  _card(CardRank.four, _d),
  _card(CardRank.six, _d),
  _card(CardRank.nine, _s),
  _card(CardRank.king, _h),
  _card(CardRank.four, _h),
  _card(CardRank.queen, _c),
  _card(CardRank.seven, _c),
  _card(CardRank.jack, _d),
  _card(CardRank.three, _s),
  _card(CardRank.eight, _h),
  _card(CardRank.ten, _c),
  _card(CardRank.ace, _s),
  _card(CardRank.five, _s),
];

/// Opens at once with most of the hand: always refuses.
final _strong = [
  _card(CardRank.ten, _h),
  _card(CardRank.jack, _h),
  _card(CardRank.queen, _h),
  _card(CardRank.king, _c),
  _card(CardRank.king, _d),
  _card(CardRank.king, _s),
  _card(CardRank.five, _c),
  _card(CardRank.six, _c),
  _card(CardRank.seven, _c),
  _card(CardRank.two, _d),
  _card(CardRank.three, _d),
  _card(CardRank.eight, _s),
  _card(CardRank.nine, _s),
  _card(CardRank.four, _h),
];

ClassicHareegMatchSnapshot _deal({
  required List<HareegCard> south,
  required List<HareegCard> east,
  required List<HareegCard> north,
  required List<HareegCard> west,
  PlayerSeat starter = PlayerSeat.south,
  ClassicHareegSetup? setup,
}) => ClassicHareegScenario.deal(
  setup: setup,
  southHand: south,
  eastHand: east,
  northHand: north,
  westHand: west,
  starter: starter,
  currentSeat: starter,
  roundNumber: 2,
).controller.toPositionSnapshot();

Future<MemoryMatchRepository> _pump(
  WidgetTester tester,
  ClassicHareegMatchSnapshot snapshot, {
  Size size = const Size(800, 400),
  AppStrings strings = AppStrings.english,
  double textScale = 1,
  MemoryMatchRepository? repository,
}) async {
  final matches = repository ?? MemoryMatchRepository();
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MaterialApp(
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(textScale)),
        child: AppStringsScope(
          strings: strings,
          child: Directionality(
            textDirection: strings.textDirection,
            child: child!,
          ),
        ),
      ),
      home: GameTableScreen(
        setup: snapshot.setup,
        session: TableSessionConfig.live(
          matchRepository: matches,
          historyRepository: MemoryMatchHistoryRepository(),
        ),
        preferences: GamePreferences.defaults(),
        onPreferencesChanged: (_) {},
        initialSnapshot: snapshot,
      ),
    ),
  );
  await tester.pump(const Duration(milliseconds: 100));
  return matches;
}

/// Takes [delay] over every save.
class _SlowMatchRepository extends MemoryMatchRepository {
  static const delay = Duration(milliseconds: 500);

  @override
  Future<void> saveActiveMatch(MatchCheckpoint checkpoint) async {
    await Future<void>.delayed(delay);
    await super.saveActiveMatch(checkpoint);
  }
}

/// Unmounts the table and lets its remaining delays run out.
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  await tester.pump(const Duration(seconds: 10));
}

Set<String> _southIds(MemoryMatchRepository matches) => {
  for (final card in matches.saved!.hands[PlayerSeat.south]!) card.id,
};

final _panel = find.byKey(const ValueKey('round-reset-panel'));
final _yes = find.byKey(const ValueKey('round-reset-yes'));
final _no = find.byKey(const ValueKey('round-reset-no'));
Finder _vote(PlayerSeat seat) =>
    find.byKey(ValueKey('round-reset-vote-${seat.name}'));

void main() {
  testWidgets('a hand without enough duplicates is not offered a reset', (
    tester,
  ) async {
    await _pump(
      tester,
      _deal(south: _weak, east: _strong, north: _weak, west: _strong),
    );
    expect(_panel, findsNothing);
    await _close(tester);
  });

  testWidgets('votes come in one at a time, and a passed vote deals again', (
    tester,
  ) async {
    final matches = await _pump(
      tester,
      _deal(south: _duplicates, east: _weak, north: _strong, west: _weak),
    );
    expect(find.text('Too many duplicates'), findsOneWidget);
    // Saved while the question is up, so leaving here loses nothing.
    expect(matches.saved, isNotNull);
    final before = _southIds(matches);

    await tester.tap(_yes);
    await tester.pump();
    expect(find.text('You asked for a reset'), findsOneWidget);
    expect(_yes, findsNothing);
    expect(_vote(PlayerSeat.east), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    expect(_vote(PlayerSeat.east), findsOneWidget);
    expect(_vote(PlayerSeat.north), findsNothing);
    await tester.pump(const Duration(seconds: 1));
    expect(_vote(PlayerSeat.north), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(_vote(PlayerSeat.west), findsOneWidget);
    await tester.pump(const Duration(seconds: 1));
    expect(find.text('Agreed. Dealing again.'), findsOneWidget);

    await tester.pump(const Duration(seconds: 2));
    expect(_panel, findsNothing);
    final saved = matches.saved!;
    expect(_southIds(matches), isNot(before));
    expect(saved.roundNumber, 2);
    expect(saved.starter, PlayerSeat.south);
    expect(
      matches.savedCheckpoint!.recorderState!.entries.single.actionId,
      startsWith('round-reset:passed:'),
    );
    await _close(tester);
  });

  testWidgets('a refused vote keeps the hand and is not offered again', (
    tester,
  ) async {
    final matches = await _pump(
      tester,
      _deal(south: _duplicates, east: _strong, north: _strong, west: _weak),
    );
    final before = _southIds(matches);
    await tester.tap(_yes);
    for (var beat = 0; beat < 4; beat++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(find.text('Refused. Play on.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(_panel, findsNothing);
    expect(_southIds(matches), before);
    expect(matches.saved!.roundResetRefusedSeats, [PlayerSeat.south]);
    await _close(tester);

    await _pump(tester, matches.saved!);
    expect(_panel, findsNothing);
    await _close(tester);
  });

  testWidgets('a CPU starter waits for the player to decide', (tester) async {
    final matches = await _pump(
      tester,
      _deal(
        south: _duplicates,
        east: [..._strong, _card(CardRank.jack, _s)],
        north: _strong,
        west: _weak,
        starter: PlayerSeat.east,
      ),
    );
    await tester.pump(const Duration(seconds: 20));
    expect(_panel, findsOneWidget);
    expect(matches.saved!.isBeforeFirstPlay, isTrue);

    await tester.tap(_no);
    for (var beat = 0; beat < 10; beat++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(_panel, findsNothing);
    expect(matches.saved!.isBeforeFirstPlay, isFalse);
    await _close(tester);
  });

  testWidgets('the player votes on a CPU request, and can tip it', (
    tester,
  ) async {
    final deal = _deal(
      south: _weak,
      east: _duplicates,
      north: _strong,
      west: _strong,
    );
    final matches = await _pump(tester, deal);
    expect(find.text('CPU East asks for a reset'), findsOneWidget);
    await tester.tap(_yes);
    await tester.pump();
    expect(_vote(PlayerSeat.south), findsOneWidget);
    for (var beat = 0; beat < 3; beat++) {
      await tester.pump(const Duration(seconds: 1));
    }
    // One of three: the player alone is not enough.
    expect(find.text('Refused. Play on.'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(matches.saved!.roundResetRefusedSeats, [PlayerSeat.east]);
    await _close(tester);

    // With one CPU on their side, the player's vote decides it.
    final close = _deal(
      south: _weak,
      east: _duplicates,
      north: _weak,
      west: _strong,
    );
    for (final (answer, outcome) in [
      (_yes, 'Agreed. Dealing again.'),
      (_no, 'Refused. Play on.'),
    ]) {
      await _pump(tester, close);
      await tester.tap(answer);
      for (var beat = 0; beat < 4; beat++) {
        await tester.pump(const Duration(seconds: 1));
        if (find.text(outcome).evaluate().isNotEmpty) break;
      }
      expect(find.text(outcome), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      await _close(tester);
    }
  });

  testWidgets('leaving mid-vote leaves no trace of it', (tester) async {
    final matches = await _pump(
      tester,
      _deal(south: _duplicates, east: _weak, north: _weak, west: _weak),
    );
    await tester.tap(_yes);
    await tester.pump(const Duration(seconds: 1));
    await _close(tester);
    expect(tester.takeException(), isNull);
    expect(matches.saved!.isBeforeFirstPlay, isTrue);
    expect(matches.saved!.roundResetRefusedSeats, isEmpty);
  });

  testWidgets('leaving while the result is being saved keeps the vote', (
    tester,
  ) async {
    final matches = await _pump(
      tester,
      _deal(south: _duplicates, east: _strong, north: _strong, west: _strong),
      repository: _SlowMatchRepository(),
    );
    await tester.pump(const Duration(seconds: 1));
    await tester.tap(_yes);
    // Stop as soon as the result shows, with its save still running.
    for (var i = 0; i < 100; i++) {
      if (find
          .text(AppStrings.english.roundResetRefused)
          .evaluate()
          .isNotEmpty) {
        break;
      }
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(matches.saved!.roundResetRefusedSeats, isEmpty);
    await _close(tester);
    expect(tester.takeException(), isNull);
    expect(matches.saved!.roundResetRefusedSeats, [PlayerSeat.south]);
  });

  for (final passes in [true, false]) {
    testWidgets(
      'leaving while the ${passes ? 'passed' : 'refused'} result shows '
      'keeps it',
      (tester) async {
        final others = passes ? _weak : _strong;
        final matches = await _pump(
          tester,
          _deal(south: _duplicates, east: others, north: others, west: others),
        );
        final before = _southIds(matches);
        await tester.tap(_yes);
        for (var beat = 0; beat < 4; beat++) {
          await tester.pump(const Duration(seconds: 1));
        }
        expect(_panel, findsOneWidget);
        await _close(tester);

        expect(tester.takeException(), isNull);
        expect(_southIds(matches), passes ? isNot(before) : before);
        expect(
          matches.saved!.roundResetRefusedSeats,
          passes ? isEmpty : [PlayerSeat.south],
        );
      },
    );
  }

  for (final strings in [AppStrings.english, AppStrings.arabic]) {
    for (final size in const [
      Size(640, 320),
      Size(740, 340),
      Size(1280, 800),
    ]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets('the panel fits ${size.width.toInt()}x'
            '${size.height.toInt()} ${strings.languageCode} x$scale', (
          tester,
        ) async {
          await _pump(
            tester,
            _deal(south: _duplicates, east: _weak, north: _strong, west: _weak),
            size: size,
            strings: strings,
            textScale: scale,
          );
          await tester.ensureVisible(_yes);
          await tester.tap(_yes);
          for (var beat = 0; beat < 4; beat++) {
            await tester.pump(const Duration(seconds: 1));
            expect(tester.takeException(), isNull);
            expect(
              tester
                  .getRect(find.byType(RoundResetPanel))
                  .overlaps(tester.getRect(find.byType(TableHudCapsule))),
              isFalse,
            );
          }
          expect(find.text(strings.roundResetPassed), findsOneWidget);
          await _close(tester);
        });
      }
    }
  }
}
