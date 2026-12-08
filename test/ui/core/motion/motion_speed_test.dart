import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/ui/core/motion/motion_speed.dart';

void main() {
  group('TableMotion', () {
    test('fast CPU turns keep a readable cadence between visible actions', () {
      const actionCount = 6;
      const gapCount = actionCount - 1;
      final fastCycle = _cpuCycleDuration(
        actionCount: actionCount,
        gapCount: gapCount,
        readPause: TableMotion.fastCpuReadPause,
        flight: TableMotion.fastCpuFlight,
        gap: TableMotion.fastCpuActionGap,
      );
      final normalCycle = _cpuCycleDuration(
        actionCount: actionCount,
        gapCount: gapCount,
        readPause: TableMotion.cpuReadPause,
        flight: TableMotion.cpuFlight,
        gap: TableMotion.cpuMove,
      );

      expect(TableMotion.fastCpuReadPause.inMilliseconds, greaterThan(0));
      expect(TableMotion.fastCpuActionGap.inMilliseconds, greaterThan(0));
      // A CPU draw has to be seen travelling from the pile to the seat.
      expect(
        TableMotion.fastCpuFlight.inMilliseconds,
        greaterThanOrEqualTo(300),
      );
      expect(fastCycle.inMilliseconds, greaterThanOrEqualTo(2200));
      expect(fastCycle, lessThan(normalCycle));
    });
  });

  group('MotionSettings', () {
    MotionSettings settings(MotionSpeed speed, {bool os = false}) =>
        MotionSettings(speed: speed, osReducedMotion: os);

    test('fast trims animations and pauses to three quarters', () {
      final fast = settings(MotionSpeed.fast);
      expect(fast.scale(TableMotion.fastCpuFlight).inMilliseconds, 255);
      expect(fast.pace(TableMotion.fastCpuReadPause).inMilliseconds, 165);
      // Stacked on fast CPU turns, a flight still reads as a trip.
      expect(
        fast.scale(TableMotion.fastCpuFlight).inMilliseconds,
        greaterThanOrEqualTo(250),
      );
    });

    test('reduced motion shortens the fade but keeps normal pacing', () {
      final reduced = settings(MotionSpeed.reduced);
      expect(reduced.reduced, isTrue);
      expect(reduced.pace(TableMotion.cpuReadPause), TableMotion.cpuReadPause);
      expect(
        reduced.pace(TableMotion.cpuPostMeldDwell),
        TableMotion.cpuPostMeldDwell,
      );
      expect(
        reduced.scale(TableMotion.cpuFlight),
        lessThan(TableMotion.cpuFlight),
      );
    });

    test('the OS reduced-motion setting wins over a picked speed', () {
      final os = settings(MotionSpeed.fast, os: true);
      expect(os.reduced, isTrue);
      expect(os.pace(TableMotion.cpuReadPause), TableMotion.cpuReadPause);
    });

    test('a reduced-motion card is fully shown before the beat ends', () {
      expect(reducedMotionFadeIn(0), 0);
      expect(reducedMotionFadeIn(0.2), closeTo(0.5, 1e-9));
      expect(reducedMotionFadeIn(0.4), 1);
      expect(reducedMotionFadeIn(1), 1);
    });
  });
}

Duration _cpuCycleDuration({
  required int actionCount,
  required int gapCount,
  required Duration readPause,
  required Duration flight,
  required Duration gap,
}) {
  return Duration(
    milliseconds:
        actionCount * (readPause + flight).inMilliseconds +
        gapCount * gap.inMilliseconds,
  );
}
