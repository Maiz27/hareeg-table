import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/classic_hareeg_setup.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/core/theme/app_theme.dart';
import 'package:hareeg_table/ui/features/game_setup/views/new_game_setup_screen.dart';

import '../../../support/test_fixtures.dart';

Future<MemoryPreferencesRepository> _pump(
  WidgetTester tester,
  AppStrings strings,
) async {
  tester.view.physicalSize = const Size(420, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  final repository = MemoryPreferencesRepository();
  await tester.pumpWidget(
    AppStringsScope(
      strings: strings,
      child: MaterialApp(
        // The app's own theme: its full-width button default once hid the
        // guide button, which the stock theme does not reproduce.
        theme: AppTheme.dark(),
        builder: (context, child) =>
            Directionality(textDirection: strings.textDirection, child: child!),
        home: NewGameSetupScreen(preferencesRepository: repository),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Finder _inSheet(String text) {
  return find.descendant(
    of: find.byType(BottomSheet),
    matching: find.text(text),
  );
}

Future<void> _scrollTo(WidgetTester tester, Finder finder) {
  return tester.scrollUntilVisible(
    finder,
    120,
    scrollable: find.descendant(
      of: find.byType(BottomSheet),
      matching: find.byType(Scrollable),
    ),
  );
}

void main() {
  for (final strings in [AppStrings.english, AppStrings.arabic]) {
    final lang = strings.languageCode;

    testWidgets('the guide button sits beside a readable title $lang', (
      tester,
    ) async {
      await _pump(tester, strings);
      final title = tester.getSize(find.text(strings.cpuDifficulty));
      final button = tester.getSize(
        find.ancestor(
          of: find.text(strings.setupGuideButton).first,
          matching: find.byType(TextButton),
        ),
      );
      // The title keeps most of the header; the button takes only what its
      // label needs.
      expect(title.width, greaterThan(button.width));
    });

    testWidgets(
      'the selected difficulty is summarised under the choice $lang',
      (tester) async {
        await _pump(tester, strings);
        final defaults = ClassicHareegSetup.defaults().cpuDifficulty;
        expect(
          find.text(strings.cpuDifficultyTagline(defaults)),
          findsOneWidget,
        );

        await tester.tap(find.text(strings.beginner));
        await tester.pumpAndSettle();
        expect(
          find.text(strings.cpuDifficultyTagline(CpuDifficulty.beginner)),
          findsOneWidget,
        );
      },
    );

    testWidgets('the difficulty guide compares every level and picks one '
        '$lang', (tester) async {
      final repository = await _pump(tester, strings);

      await tester.tap(find.text(strings.setupGuideButton).first);
      await tester.pumpAndSettle();

      expect(_inSheet(strings.cpuDifficultyGuideTitle), findsOneWidget);
      expect(_inSheet(strings.setupGuideSelected), findsOneWidget);
      for (final difficulty in CpuDifficulty.values) {
        for (final trait in strings.cpuDifficultyTraits(difficulty)) {
          await _scrollTo(tester, _inSheet(trait));
          expect(_inSheet(trait), findsOneWidget);
        }
      }

      final expertTrait = _inSheet(
        strings.cpuDifficultyTraits(CpuDifficulty.expert).last,
      );
      await _scrollTo(tester, expertTrait);
      await tester.tap(expertTrait);
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(
        find.text(strings.cpuDifficultyTagline(CpuDifficulty.expert)),
        findsOneWidget,
      );
      expect(repository.preferences.setup.cpuDifficulty, CpuDifficulty.expert);
    });

    testWidgets('the strictness guide spells out each tier $lang', (
      tester,
    ) async {
      final repository = await _pump(tester, strings);

      await tester.tap(find.text(strings.setupGuideButton).last);
      await tester.pumpAndSettle();

      expect(_inSheet(strings.tableStrictnessGuideTitle), findsOneWidget);
      // Tiers share some lines ("Hints: none."), so check each tier's own
      // card once it is scrolled into view.
      for (final tier in TableStrictness.values) {
        final tagline = _inSheet(strings.tableStrictnessDescription(tier));
        await _scrollTo(tester, tagline);
        final card = find.ancestor(of: tagline, matching: find.byType(Row));
        for (final trait in strings.tableStrictnessTraits(tier)) {
          expect(
            find.descendant(of: card.first, matching: find.text(trait)),
            findsOneWidget,
          );
        }
      }

      final strict = _inSheet(
        strings.tableStrictnessTraits(TableStrictness.strict).first,
      );
      await _scrollTo(tester, strict);
      await tester.tap(strict);
      await tester.pumpAndSettle();

      expect(
        repository.preferences.setup.tableStrictness,
        TableStrictness.strict,
      );
    });

    testWidgets('dismissing a guide leaves the choice alone $lang', (
      tester,
    ) async {
      final repository = await _pump(tester, strings);
      final before = repository.preferences.setup.cpuDifficulty;

      await tester.tap(find.text(strings.setupGuideButton).first);
      await tester.pumpAndSettle();
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
      expect(repository.preferences.setup.cpuDifficulty, before);
    });
  }
}
