import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/core/motion/motion_speed.dart';
import 'package:hareeg_table/ui/features/settings/views/settings_labels.dart';

void main() {
  const strings = AppStrings.english;

  test('each motion speed says what it does', () {
    expect(
      motionSpeedHint(MotionSpeed.normal, strings),
      strings.normalMotionHint,
    );
    expect(motionSpeedHint(MotionSpeed.fast, strings), strings.fastMotionHint);
    expect(
      motionSpeedHint(MotionSpeed.reduced, strings),
      strings.reducedMotionHint,
    );
  });

  test(
    'a device asking for less motion is named over the pick it overrides',
    () {
      // Review finding: the OS setting forces reduced motion, so describing the
      // picked Fast speed would be wrong.
      for (final speed in [MotionSpeed.normal, MotionSpeed.fast]) {
        expect(
          motionSpeedHint(speed, strings, osReducedMotion: true),
          strings.osReducedMotionHint,
        );
      }
      expect(
        motionSpeedHint(MotionSpeed.reduced, strings, osReducedMotion: true),
        strings.reducedMotionHint,
      );
    },
  );
}
