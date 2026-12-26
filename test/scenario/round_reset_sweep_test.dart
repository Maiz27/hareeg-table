import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_action_transcript.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_recorder.dart';
import 'package:hareeg_table/domain/classic_hareeg/reporting/match_report_replay.dart';

import 'classic_hareeg_match_driver.dart';
import 'invariants/match_invariants.dart';

/// Matches where CPU seats really ask for resets, played on past them.
///
/// Resets are rare, so these seeds were picked for having some, and each case
/// lists the ones it must hit. A change to the deal or to how CPUs judge a
/// hand moves them; pick new seeds that still cover a pass, a refusal, a later
/// round and two passes in a row.
void main() {
  final cases =
      <
        ({CpuDifficulty difficulty, int seed, int actions, List<String> resets})
      >[
        (
          difficulty: CpuDifficulty.casual,
          seed: 116,
          actions: 150,
          resets: ['R1 north refused'],
        ),
        (
          difficulty: CpuDifficulty.beginner,
          seed: 10,
          actions: 250,
          resets: ['R2 east passed', 'R2 west passed'],
        ),
        (
          difficulty: CpuDifficulty.casual,
          seed: 14,
          actions: 320,
          resets: ['R4 west passed'],
        ),
      ];

  for (final c in cases) {
    test(
      '${c.difficulty.name} seed ${c.seed} plays and replays through '
      '${c.resets.join(', ')}',
      timeout: const Timeout(Duration(minutes: 2)),
      () {
        final setup = ClassicHareegSetup.defaults().copyWith(
          cpuDifficulty: c.difficulty,
          jokerCount: 4,
        );
        final checker = MatchInvariantChecker(setup: setup, seed: c.seed);
        final recorder = MatchRecorder();
        final resets = <String>[];
        var round = 1;
        ClassicHareegMatchDriver(actionLimit: c.actions, roundResets: true).run(
          setup: setup,
          seed: c.seed,
          recorder: recorder,
          onStep: checker.checkStep,
          onRoundEnd: (report) {
            checker.checkRound(report);
            round = report.roundNumber + 1;
            // Every round's end, resets included, is where the replay lands too.
            expect(
              replayTranscript(
                recorder.transcript!,
                expected: report.snapshotAtRoundOver,
              ).mismatches,
              isEmpty,
            );
          },
          onRoundReset: (seat, resolution) => resets.add(
            'R$round ${seat.name} ${resolution.passed ? 'passed' : 'refused'}',
          ),
        );
        expect(resets, c.resets);
        // The round with the last reset was played out and compared above.
        expect('R$round'.compareTo(resets.last), greaterThan(0));

        final transcript = MatchActionTranscript.fromJson(
          (jsonDecode(jsonEncode(recorder.transcript!.toJson())) as Map).cast(),
        );
        expect(replayTranscript(transcript).matches, isTrue);
      },
    );
  }
}
