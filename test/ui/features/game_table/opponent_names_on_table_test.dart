import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/data/persistence/preferences_repository.dart';
import 'package:hareeg_table/domain/classic_hareeg/game/classic_hareeg_match_snapshot.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/features/game_table/table_session_config.dart';
import 'package:hareeg_table/ui/features/game_table/views/game_table_screen.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/score_overlay.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/seat_plate.dart';
import 'package:hareeg_table/ui/features/game_table/widgets/table_hud_capsule.dart';
import 'package:hareeg_table/ui/features/learning/practice/core_turn_practice_pack.dart';
import 'package:hareeg_table/ui/features/learning/practice/practice_session.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/max_content_table_fixture.dart';
import '../../../support/practice_widget_harness.dart';
import '../../../support/test_fixtures.dart';
import '../../../support/tooltip_finder.dart';

/// Seats the three longest names: Khalid, Hassan and Yousif.
const _names = OpponentNames(193);

Future<void> _pump(
  WidgetTester tester, {
  required Size size,
  AppStrings strings = AppStrings.english,
  double textScale = 1,
}) async {
  final snapshot = ClassicHareegMatchSnapshot.fromJson({
    ...maximumContentSnapshot().toJson(),
    'matchSeed': _names.matchSeed,
  });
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
          matchRepository: MemoryMatchRepository(),
          historyRepository: MemoryMatchHistoryRepository(),
        ),
        preferences: GamePreferences.defaults(),
        onPreferencesChanged: (_) {},
        initialSnapshot: snapshot,
      ),
    ),
  );
  await tester.pump(const Duration(seconds: 1));
}

void main() {
  const names = _names;
  const cpuSeats = [PlayerSeat.east, PlayerSeat.north, PlayerSeat.west];

  testWidgets('the plates, their semantics and the score sheet use the names', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, size: const Size(800, 400));

    for (final seat in cpuSeats) {
      final name = names.nameFor(seat)!.english;
      expect(
        find.descendant(
          of: find.byType(SeatPlate),
          matching: find.text(name),
        ),
        findsOneWidget,
      );
      final position = seat.name[0].toUpperCase() + seat.name.substring(1);
      expect(
        find.bySemanticsLabel(RegExp('^$name \\($position\\), ')),
        findsOneWidget,
      );
    }
    semantics.dispose();

    await tester.tap(find.tooltip('Scores'));
    await tester.pump(const Duration(seconds: 1));
    for (final seat in cpuSeats) {
      expect(
        find.descendant(
          of: find.byType(ScoreOverlay),
          matching: find.textContaining(names.nameFor(seat)!.english),
        ),
        findsWidgets,
      );
    }
    expect(find.textContaining('CPU'), findsNothing);
  });

  testWidgets('a lesson keeps directional labels, as its copy does', (
    tester,
  ) async {
    final session = PracticeSession(script: CoreTurnPracticePack.turnRhythm());
    await tester.pumpWidget(practiceTable(session, onFinished: (_) {}));
    await tester.pumpAndSettle();

    final plates = tester.widgetList<SeatPlate>(find.byType(SeatPlate));
    expect(plates.map((plate) => plate.name), everyElement(isNull));
    expect(
      plates.map((plate) => plate.label),
      unorderedEquals(['CPU North', 'CPU East', 'CPU West']),
    );
  });

  for (final size in const [Size(740, 340), Size(640, 360), Size(1280, 800)]) {
    for (final strings in [AppStrings.english, AppStrings.arabic]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          'named plates stay on the table and clear of the HUD at '
          '${size.width.toInt()}x${size.height.toInt()} '
          '${strings.languageCode} x$scale',
          (tester) async {
            await _pump(tester, size: size, strings: strings, textScale: scale);
            expect(tester.takeException(), isNull);

            final hud = tester.getRect(find.byType(TableHudCapsule));
            final plates = find.byType(SeatPlate);
            expect(plates, findsNWidgets(3));
            for (final element in plates.evaluate()) {
              final rect = tester.getRect(find.byWidget(element.widget));
              expect((Offset.zero & size).contains(rect.topLeft), isTrue);
              expect((Offset.zero & size).contains(rect.bottomRight), isTrue);
              expect(rect.overlaps(hud), isFalse, reason: '$rect over $hud');
            }
          },
        );
      }
    }
  }
}
