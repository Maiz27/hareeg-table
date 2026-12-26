import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/features/learning/views/practice_reading_panel_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../support/test_fixtures.dart';

void main() {
  for (final strings in [AppStrings.english, AppStrings.arabic]) {
    final panels = {
      'match-win': [
        strings.practiceMatchWinIntro,
        strings.practiceMatchWinPointsLine,
        strings.practiceMatchWinOutLine,
        strings.practiceMatchWinStarterLine,
        strings.practiceMatchWinDrawLine,
        strings.practiceMatchWinDrawAfterLine,
        strings.practiceMatchWinOutro,
      ],
      'round-reset': [
        strings.practiceRoundResetIntro,
        strings.practiceRoundResetPairsLine,
        strings.practiceRoundResetJokerLine,
        strings.practiceRoundResetVoteLine,
        strings.practiceRoundResetAfterLine,
        strings.practiceRoundResetRefusedLine,
        strings.practiceRoundResetOutro,
      ],
    };
    for (final MapEntry(key: lessonId, value: lines) in panels.entries) {
      testWidgets(
        'the $lessonId panel fits a narrow phone (${strings.languageCode})',
        (tester) async {
          tester.view.physicalSize = const Size(320, 1600);
          tester.view.devicePixelRatio = 1;
          addTearDown(tester.view.reset);
          await tester.pumpWidget(
            MaterialApp(
              home: AppStringsScope(
                strings: strings,
                child: Directionality(
                  textDirection: strings.textDirection,
                  child: PracticeReadingPanelScreen(
                    lessonId: lessonId,
                    learningRepository: MemoryLearningProgressRepository(),
                  ),
                ),
              ),
            ),
          );
          await tester.pumpAndSettle();

          expect(tester.takeException(), isNull);
          for (final line in lines) {
            expect(find.text(line), findsOneWidget);
          }
        },
      );
    }
  }
}
