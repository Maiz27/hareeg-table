import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_game_controller.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_round.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/round_seed_algorithm.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/domain/classic_hareeg/replay/match_replay_timeline.dart';
import 'package:hareeg_table/domain/classic_hareeg/replay/replay_branch_seed.dart';
import 'package:hareeg_table/domain/classic_hareeg/replay/review_observation.dart';
import 'package:hareeg_table/domain/classic_hareeg/replay/score_book.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_action_transcript.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_recorder.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_report_replay.dart';

const _seats = PlayerSeat.values;
final _setup = ClassicHareegSetup.defaults();
final _savedAt = DateTime.utc(2026, 6, 1);

/// A fresh deal of round [roundNumber] in a match seeded with 42.
ClassicHareegMatchSnapshot _deal(
  int seed, {
  List<PlayerSeat> activeSeats = _seats,
  PlayerSeat starter = PlayerSeat.south,
  int roundNumber = 3,
  Map<PlayerSeat, int> scores = const {PlayerSeat.east: 9, PlayerSeat.west: -4},
}) {
  final round = ClassicHareegRound.deal(
    setup: _setup,
    seed: seed,
    activeSeats: activeSeats,
    starterOverride: starter,
  );
  return ClassicHareegMatchSnapshot(
    setup: _setup,
    hands: round.hands,
    stock: round.stock,
    discardPile: round.discardPile,
    starter: starter,
    currentSeat: starter,
    turnPhase: round.turnPhase,
    savedAt: _savedAt,
    seed: seed,
    matchSeed: roundNumber == 1 ? seed : 42,
    activeSeats: activeSeats,
    roundNumber: roundNumber,
    scores: {for (final seat in _seats) seat: scores[seat] ?? 0},
    roundSeedAlgorithm: RoundSeedAlgorithm.exact32,
  );
}

bool _qualifies(ClassicHareegMatchSnapshot deal, PlayerSeat seat) =>
    ClassicHareegRoundResetRules.handQualifies(deal.hands[seat]!);

/// First deal, by seed, where every seat of [asking] may ask.
ClassicHareegMatchSnapshot _dealWhere(
  Set<PlayerSeat> asking, {
  List<PlayerSeat> activeSeats = _seats,
  PlayerSeat starter = PlayerSeat.south,
  int roundNumber = 3,
  bool Function(ClassicHareegMatchSnapshot deal)? also,
}) {
  for (var seed = 1; seed < 200000; seed++) {
    final deal = _deal(
      seed,
      activeSeats: activeSeats,
      starter: starter,
      roundNumber: roundNumber,
    );
    if (asking.every((seat) => _qualifies(deal, seat)) &&
        (also == null || also(deal))) {
      return deal;
    }
  }
  throw StateError('No deal found.');
}

ClassicHareegGameController _table(
  ClassicHareegMatchSnapshot snapshot, {
  MatchRecorder? recorder,
}) => ClassicHareegGameController.fromSnapshot(
  snapshot,
  now: () => _savedAt,
  recorder: recorder,
  roundResetsEnabled: true,
);

RoundResetResolution _settle(
  ClassicHareegGameController controller,
  PlayerSeat requester, {
  required bool agree,
}) => controller.resolveRoundReset(
  requester: requester,
  votes: {
    for (final seat in controller.roundResetVotersFor(requester)) seat: agree,
  },
)!;

ClassicHareegMatchSnapshot _roundTrip(ClassicHareegMatchSnapshot snapshot) =>
    ClassicHareegMatchSnapshot.fromJson(
      (jsonDecode(jsonEncode(snapshot.toJson())) as Map).cast(),
    );

void _discardOnce(ClassicHareegGameController controller) {
  final seat = controller.currentSeat;
  final action = controller
      .legalActionIdsFor(seat)
      .firstWhere((id) => id.startsWith(ClassicHareegActionIds.discardPrefix));
  expect(controller.applyAction(action).isSuccess, isTrue);
}

List<ReplayFrame> _replay(
  MatchRecorder recorder,
  ClassicHareegGameController live,
) {
  // Through JSON, as a saved match or report would be.
  final transcript = MatchActionTranscript.fromJson(
    (jsonDecode(jsonEncode(recorder.transcript!.toJson())) as Map).cast(),
  );
  final outcome = MatchReplayTimeline.build(transcript);
  expect(outcome, isA<ReplayTimelineBuilt>());
  final timeline = (outcome as ReplayTimelineBuilt).timeline;
  expect(timeline.verifyAgainst(live.toPositionSnapshot()), isEmpty);
  return timeline.frames;
}

void main() {
  group('who may ask', () {
    final deal = _dealWhere({PlayerSeat.east});

    test('an active seat with a qualifying hand, out of turn too', () {
      final table = _table(deal);
      expect(table.currentSeat, PlayerSeat.south);
      for (final seat in _seats) {
        expect(table.canRequestRoundReset(seat), _qualifies(deal, seat));
      }
      expect(table.roundResetVotersFor(PlayerSeat.east), [
        PlayerSeat.north,
        PlayerSeat.west,
        PlayerSeat.south,
      ]);
    });

    test('nobody unless the table offers resets', () {
      final table = ClassicHareegGameController.fromSnapshot(deal);
      expect(table.canRequestRoundReset(PlayerSeat.east), isFalse);
      final fresh = ClassicHareegGameController.fromRound(
        ClassicHareegRound.deal(setup: _setup, seed: deal.seed),
      );
      expect(fresh.canRequestRoundReset(PlayerSeat.east), isFalse);
      expect(
        ClassicHareegGameController.fromRound(
          ClassicHareegRound.deal(setup: _setup, seed: deal.seed),
          roundResetsEnabled: true,
        ).canRequestRoundReset(PlayerSeat.east),
        isTrue,
      );
    });

    test('nobody once anyone has played, and never again on resume', () {
      final table = _table(deal);
      _discardOnce(table);
      expect(table.canRequestRoundReset(PlayerSeat.east), isFalse);
      for (final saved in [table.toSnapshot(), table.toPositionSnapshot()]) {
        expect(
          _table(_roundTrip(saved)).canRequestRoundReset(PlayerSeat.east),
          isFalse,
        );
      }
    });

    test('a rejected action does not count as playing', () {
      final table = _table(deal);
      expect(table.applyAction('draw-stock').isSuccess, isFalse);
      expect(table.applyAction('round-reset:passed:').isSuccess, isFalse);
      expect(table.canRequestRoundReset(PlayerSeat.east), isTrue);
    });

    test('a play taken back still closes the window, on resume too', () {
      // South owns a run besides its own cards; the board ends up looking dealt.
      final run = [
        for (final rank in [CardRank.nine, CardRank.ten, CardRank.jack])
          HareegCard.standard(
            rank: rank,
            suit: CardSuit.hearts,
            deckIndex: 9,
          ),
      ];
      final json = deal.toJson();
      final hands = {...json['hands']! as Map<String, Object?>};
      hands['south'] = [
        for (final card in [...run, ...deal.hands[PlayerSeat.south]!])
          card.toJson(),
      ];
      final table = _table(
        ClassicHareegMatchSnapshot.fromJson({...json, 'hands': hands}),
      );
      final laid = table.applyAction(
        ClassicHareegActionIds.playMeldActionId(run.map((card) => card.id)),
      );
      expect(laid.isSuccess, isTrue, reason: laid.message);

      // The rollback save hands the meld back, so its board looks untouched.
      final rolledBack = _roundTrip(table.toSnapshot());
      expect(rolledBack.boardLooksUntouched, isTrue);
      expect(rolledBack.isBeforeFirstPlay, isFalse);
      expect(
        _table(rolledBack).canRequestRoundReset(PlayerSeat.east),
        isFalse,
      );

      expect(
        table.applyAction(ClassicHareegActionIds.returnOpeningMelds).isSuccess,
        isTrue,
      );
      expect(table.canRequestRoundReset(PlayerSeat.east), isFalse);
      expect(
        _table(
          _roundTrip(table.toPositionSnapshot()),
        ).canRequestRoundReset(PlayerSeat.east),
        isFalse,
      );
    });

    test('the vote map must name exactly the voters', () {
      final table = _table(deal);
      for (final votes in [
        const <PlayerSeat, bool>{},
        const {PlayerSeat.south: true, PlayerSeat.north: true},
        {for (final seat in _seats) seat: true},
        const {
          PlayerSeat.south: true,
          PlayerSeat.north: true,
          PlayerSeat.east: true,
        },
      ]) {
        expect(
          table.resolveRoundReset(requester: PlayerSeat.east, votes: votes),
          isNull,
        );
      }
      expect(table.canRequestRoundReset(PlayerSeat.east), isTrue);
    });
  });

  group('a passed reset', () {
    for (final active in [
      _seats,
      [PlayerSeat.south, PlayerSeat.east, PlayerSeat.west],
      [PlayerSeat.south, PlayerSeat.west],
    ]) {
      test('changes only the cards with ${active.length} seats', () {
        final deal = _dealWhere(
          {PlayerSeat.south},
          activeSeats: active,
          starter: PlayerSeat.west,
        );
        final table = _table(deal);
        final before = table.toPositionSnapshot(savedAt: _savedAt).toJson();
        final voters = table.roundResetVotersFor(PlayerSeat.south);
        expect(voters, hasLength(active.length - 1));

        // The fewest agreeing votes that still pass.
        final needed = (voters.length + 1) ~/ 2;
        final resolution = table.resolveRoundReset(
          requester: PlayerSeat.south,
          votes: {
            for (final (index, seat) in voters.indexed) seat: index < needed,
          },
          savedAt: _savedAt,
        )!;
        expect(resolution.passed, isTrue);

        final redealt = _table(resolution.redeal!);
        final after = redealt.toPositionSnapshot(savedAt: _savedAt).toJson();
        expect(after['hands'], isNot(before['hands']));
        expect(redealt.seed, isNot(deal.seed));
        for (final dealt in [before, after]) {
          dealt
            ..remove('hands')
            ..remove('stock')
            ..remove('seed');
        }
        expect(after, before);
        for (final seat in _seats) {
          expect(
            redealt.cardCountFor(seat),
            !active.contains(seat)
                ? 0
                : seat == PlayerSeat.west
                ? 15
                : 14,
          );
        }

        // One vote fewer is refused.
        expect(
          _table(deal)
              .resolveRoundReset(
                requester: PlayerSeat.south,
                votes: {
                  for (final (index, seat) in voters.indexed)
                    seat: index < needed - 1,
                },
              )!
              .passed,
          isFalse,
        );
      });
    }

    test('deals from a fixed, reproducible seed', () {
      final flow = _table(_dealWhere({PlayerSeat.east}));
      final first = _settle(flow, PlayerSeat.east, agree: true).redeal!;
      expect(
        first.seed,
        _settle(
          _table(_dealWhere({PlayerSeat.east})),
          PlayerSeat.east,
          agree: true,
        ).redeal!.seed,
      );
      // Pinned: recorded resets replay only while this arithmetic holds.
      final pinned = _table(
        ClassicHareegMatchSnapshot.fromJson({
          ..._dealWhere({PlayerSeat.east}).toJson(),
          'seed': 42,
        }),
      );
      expect(
        _settle(pinned, PlayerSeat.east, agree: true).redeal!.seed,
        1707019912,
      );
    });

    test('keeps the match seed when round one is dealt again', () {
      final deal = _dealWhere({PlayerSeat.east}, roundNumber: 1);
      // As an old save, which only knows the match seed through its first seed.
      final legacy = ClassicHareegMatchSnapshot.fromJson(
        deal.toJson()..remove('matchSeed'),
      );
      for (final snapshot in [deal, legacy]) {
        final redeal = _settle(
          _table(snapshot),
          PlayerSeat.east,
          agree: true,
        ).redeal!;
        expect(_table(_roundTrip(redeal)).matchSeed, deal.seed);
        expect(redeal.roundNumber, 1);
      }
    });

    test('retires the old deal', () {
      final table = _table(_dealWhere({PlayerSeat.east}));
      _settle(table, PlayerSeat.east, agree: true);
      expect(table.canRequestRoundReset(PlayerSeat.east), isFalse);
      final discard = table
          .legalActionIdsFor(table.currentSeat)
          .firstWhere(
            (id) => id.startsWith(ClassicHareegActionIds.discardPrefix),
          );
      expect(table.applyAction(discard).isSuccess, isFalse);
    });

    test('resumes at the open window of the new deal', () {
      final deal = _dealWhere(
        {PlayerSeat.east},
        also: (deal) => _qualifies(
          _settle(_table(deal), PlayerSeat.east, agree: true).redeal!,
          PlayerSeat.east,
        ),
      );
      final redealt = _table(
        _settle(_table(deal), PlayerSeat.east, agree: true).redeal!,
      );
      final resumed = _table(_roundTrip(redealt.toPositionSnapshot()));
      expect(resumed.canRequestRoundReset(PlayerSeat.east), isTrue);
      _discardOnce(resumed);
      expect(resumed.canRequestRoundReset(PlayerSeat.east), isFalse);
    });
  });

  group('a refused reset', () {
    final deal = _dealWhere({PlayerSeat.east, PlayerSeat.north});

    test('changes nothing but the seat that asked, across a save', () {
      final table = _table(deal);
      final before = table.toPositionSnapshot(savedAt: _savedAt).toJson();
      expect(before.containsKey('roundResetRefusedSeats'), isFalse);
      expect(before.containsKey('roundPlayStarted'), isFalse);

      expect(_settle(table, PlayerSeat.east, agree: false).passed, isFalse);
      final saved = table.toPositionSnapshot(savedAt: _savedAt);
      expect(saved.toJson(), {
        ...before,
        'roundResetRefusedSeats': ['east'],
      });
      for (final live in [
        table,
        _table(_roundTrip(saved)),
        _table(_roundTrip(table.toSnapshot())),
      ]) {
        expect(live.canRequestRoundReset(PlayerSeat.east), isFalse);
        expect(live.canRequestRoundReset(PlayerSeat.north), isTrue);
      }
    });

    test('is forgotten when another seat gets the new deal', () {
      final table = _table(deal);
      _settle(table, PlayerSeat.east, agree: false);
      final redeal = _settle(table, PlayerSeat.north, agree: true).redeal!;
      expect(redeal.roundResetRefusedSeats, isEmpty);
    });
  });

  group('replay', () {
    test('reaches the same state after a refusal and a pass', () {
      for (final roundNumber in [1, 3]) {
        // North asks while South is to play, then South itself.
        final recorder = MatchRecorder();
        final deal = _dealWhere({
          PlayerSeat.north,
          PlayerSeat.south,
        }, roundNumber: roundNumber, starter: PlayerSeat.east);
        var table = _table(deal, recorder: recorder);
        table.resolveRoundReset(
          requester: PlayerSeat.north,
          votes: const {
            PlayerSeat.south: false,
            PlayerSeat.east: true,
            PlayerSeat.west: false,
          },
        );
        table = _table(
          _settle(table, PlayerSeat.south, agree: true).redeal!,
          recorder: recorder,
        );
        _discardOnce(table);

        final frames = _replay(recorder, table);
        expect(frames.map((frame) => frame.kind), [
          ReplayFrameKind.initial,
          ReplayFrameKind.roundReset,
          ReplayFrameKind.roundReset,
          ReplayFrameKind.actionApplied,
        ]);
        expect(frames.map((frame) => frame.roundNumber).toSet(), {roundNumber});

        final refused = frames[1];
        expect(refused.appliedEntry!.seat, PlayerSeat.north);
        expect(refused.roundReset!.passed, isFalse);
        expect(refused.roundReset!.votes, {
          PlayerSeat.south: false,
          PlayerSeat.east: true,
          PlayerSeat.west: false,
        });
        expect(refused.snapshot.hands, deal.hands);

        final passed = frames[2];
        expect(passed.appliedEntry!.seat, PlayerSeat.south);
        expect(passed.snapshot.currentSeat, PlayerSeat.east);
        expect(passed.roundReset!.passed, isTrue);
        expect(passed.snapshot.hands, isNot(deal.hands));
        expect(passed.snapshot.isBeforeFirstPlay, isTrue);
        expect(frames[3].roundReset, isNull);

        // A vote is not a move, so it is never reviewed as one.
        expect(
          () => ReviewObservation.fromFrames(
            previous: frames[0],
            applied: refused,
          ),
          throwsArgumentError,
        );

        // Branching from the new deal starts on it, with resets closed.
        final branch = ReplayBranchSeed.fromFrame(
          passed,
          nextFrame: frames[3],
          branchStart: _savedAt,
        )!;
        expect(branch.advancedPastRoundEnd, isFalse);
        expect(branch.snapshot.hands, passed.snapshot.hands);
        final sandbox = ClassicHareegGameController.fromSnapshot(
          branch.snapshot,
        );
        for (final seat in _seats) {
          expect(sandbox.canRequestRoundReset(seat), isFalse);
        }

        final book = ScoreBookReader(recorder.transcript!);
        while (book.step()) {}
        expect(book.firstRound, roundNumber);
        expect(book.completedTotals(), isEmpty);
      }
    });

    test('follows two passed resets in a row and a resumed recorder', () {
      final deal = _dealWhere(
        {PlayerSeat.east},
        roundNumber: 1,
        also: (deal) => _qualifies(
          _settle(_table(deal), PlayerSeat.east, agree: true).redeal!,
          PlayerSeat.west,
        ),
      );
      var recorder = MatchRecorder();
      var table = _table(deal, recorder: recorder);
      table = _table(
        _settle(table, PlayerSeat.east, agree: true).redeal!,
        recorder: recorder,
      );
      // Save and resume between the two resets.
      recorder = MatchRecorder.restore(
        MatchRecorderState.fromJson(
          (jsonDecode(jsonEncode(recorder.toState().toJson())) as Map).cast(),
        ),
      );
      table = _table(
        _roundTrip(table.toPositionSnapshot()),
        recorder: recorder,
      );
      final second = _settle(table, PlayerSeat.west, agree: true).redeal!;
      table = _table(second, recorder: recorder);

      // Reported before anyone plays: the last entry is the reset itself.
      expect(_replay(recorder, table), hasLength(3));
      _discardOnce(table);
      final frames = _replay(recorder, table);
      expect({
        for (final frame in frames.take(3)) frame.snapshot.seed,
      }, hasLength(3));
      expect(frames.last.snapshot.matchSeed, deal.seed);
    });

    test('retries the legacy web deal for an unversioned recording', () {
      final deal = _dealWhere({PlayerSeat.east}, roundNumber: 1);
      final recorder = MatchRecorder();
      final web = ClassicHareegMatchSnapshot.fromJson({
        ...deal.toJson(),
        'roundSeedAlgorithm': RoundSeedAlgorithm.legacyWeb.name,
      });
      var table = _table(web, recorder: recorder);
      table = _table(
        _settle(table, PlayerSeat.east, agree: true).redeal!,
        recorder: recorder,
      );
      // A card only the legacy deal gives South, so the exact deal must fail.
      final exact = _settle(_table(deal), PlayerSeat.east, agree: true).redeal!;
      final card = table
          .handFor(PlayerSeat.south)
          .firstWhere(
            (card) => !exact.hands[PlayerSeat.south]!.contains(card),
          );
      expect(
        table
            .applyAction('${ClassicHareegActionIds.discardPrefix}${card.id}')
            .isSuccess,
        isTrue,
      );
      final transcript = MatchActionTranscript(
        initialSnapshot: ClassicHareegMatchSnapshot.fromJson(
          deal.toJson()..remove('roundSeedAlgorithm'),
        ),
        entries: recorder.transcript!.entries,
      );
      expect(
        replayTranscript(
          transcript,
          expected: table.toPositionSnapshot(),
        ).mismatches,
        isEmpty,
      );
    });

    test('refuses a reset that could not have happened', () {
      final deal = _dealWhere(
        {PlayerSeat.east},
        also: (deal) => !_qualifies(deal, PlayerSeat.north),
      );
      ReplayTimelineFailureKind? failureOf(PlayerSeat seat, String actionId) {
        final outcome = MatchReplayTimeline.build(
          MatchActionTranscript(
            initialSnapshot: deal,
            entries: [
              MatchActionTranscriptEntry(
                order: 0,
                seat: seat,
                roundNumber: 3,
                phase: TurnPhase.action,
                actionId: actionId,
              ),
            ],
          ),
        );
        return outcome is ReplayTimelineFailed ? outcome.failure.kind : null;
      }

      const all = 'north=agree,west=agree';
      expect(
        failureOf(PlayerSeat.east, 'round-reset:passed:south=agree,$all'),
        isNull,
      );
      for (final (seat, id) in [
        // Unknown shape, contradictory outcome, missing voter, wrong voter.
        (PlayerSeat.east, 'round-reset:v9'),
        (PlayerSeat.east, 'round-reset:refused:south=agree,$all'),
        (PlayerSeat.east, 'round-reset:passed:$all'),
        (PlayerSeat.east, 'round-reset:passed:east=agree,$all'),
        // North's hand does not qualify.
        (
          PlayerSeat.north,
          'round-reset:passed:south=agree,east=agree,west=agree',
        ),
      ]) {
        expect(
          failureOf(seat, id),
          ReplayTimelineFailureKind.actionRejected,
          reason: '${seat.name} $id',
        );
      }
    });
  });
}
