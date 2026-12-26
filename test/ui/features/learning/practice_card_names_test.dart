import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/l10n/app_strings.dart';
import 'package:hareeg_table/ui/features/learning/models/practice_catalog.dart';
import 'package:hareeg_table/ui/features/learning/models/practice_lesson_registry.dart';

/// A lesson step points at cards on a fixed board, so both languages must name
/// the same ones. Arabic once told players to use cards that weren't there.
///
/// Only names are compared: ranks the English names must appear in the Arabic,
/// and the suits must match exactly.
void main() {
  test('Arabic lesson steps name the same cards as the English', () {
    final mismatches = <String>[];
    var ranksChecked = 0;

    for (final lesson in PracticeCatalog.lessons) {
      final script = PracticeLessonRegistry.scriptFor(lesson.id);
      if (script == null) continue;
      for (final (index, step) in script.steps.indexed) {
        for (final text in [
          step.prompt,
          ?step.hint,
          ?step.successNote,
          ?step.holdNote,
        ]) {
          final english = text(AppStrings.english);
          final arabic = text(AppStrings.arabic);
          final ranks = _englishRanks(english);
          ranksChecked += ranks.length;
          final missing = ranks.where(
            (r) => !_arabicRanks[r]!.hasMatch(arabic),
          );
          final englishSuits = _suitsIn(english, _englishSuits);
          final arabicSuits = _suitsIn(arabic, _arabicSuits);
          if (missing.isNotEmpty ||
              englishSuits.length != arabicSuits.length ||
              !englishSuits.containsAll(arabicSuits)) {
            mismatches.add(
              '${lesson.id} step ${index + 1}: '
              'missing ranks ${missing.map((r) => r.name)}, '
              'suits ${englishSuits.map((s) => s.name)} vs '
              '${arabicSuits.map((s) => s.name)}\n  $english\n  $arabic',
            );
          }
        }
      }
    }

    expect(ranksChecked, isPositive);
    expect(mismatches, isEmpty, reason: mismatches.join('\n'));
  });
}

Set<CardSuit> _suitsIn(String text, Map<CardSuit, RegExp> names) => {
  for (final MapEntry(key: suit, value: name) in names.entries)
    if (name.hasMatch(text)) suit,
};

final _englishSuits = {
  CardSuit.spades: RegExp(r'♠|\bspades?\b'),
  CardSuit.hearts: RegExp(r'♥|\bhearts?\b'),
  CardSuit.diamonds: RegExp(r'♦|\bdiamonds?\b'),
  CardSuit.clubs: RegExp(r'♣|\bclubs?\b'),
};

final _arabicSuits = {
  CardSuit.spades: RegExp('♠|بستوني'),
  // With the article: "مقلوبة" (face-down) also contains "قلوب".
  CardSuit.hearts: RegExp('♥|القلوب'),
  CardSuit.diamonds: RegExp('♦|ديناري'),
  CardSuit.clubs: RegExp('♣|سباتي'),
};

/// Ranks [text] names as cards. Number words count only where they can't be a
/// quantity: as a plural ("eights"), with a suit, or beside a suit symbol.
Set<CardRank> _englishRanks(String text) {
  // "6-7-8 of clubs" names three cards.
  text = text.replaceAllMapped(
    RegExp(r'\b(\d+(?:-\d+)+) of (\w+)'),
    (run) => run[1]!.split('-').map((pip) => '$pip of ${run[2]}').join(', '),
  );

  bool names(CardRank rank) {
    final word = rank.name;
    final plural = rank == CardRank.six ? 'sixes' : '${word}s';
    final isFace = rank.index >= CardRank.jack.index || rank == CardRank.ace;
    final symbol = isFace ? word[0].toUpperCase() : '${_pips[rank]}';
    return RegExp(
      '\\b$plural\\b'
      '|\\b($word|$symbol) of (spades|hearts|diamonds|clubs)\\b'
      '|\\b$symbol[♠♥♦♣]'
      '${isFace ? '|\\b$word\\b' : ''}',
      caseSensitive: !isFace,
    ).hasMatch(text);
  }

  return {
    for (final rank in CardRank.values)
      if (names(rank)) rank,
  };
}

const _pips = {
  CardRank.two: 2,
  CardRank.three: 3,
  CardRank.four: 4,
  CardRank.five: 5,
  CardRank.six: 6,
  CardRank.seven: 7,
  CardRank.eight: 8,
  CardRank.nine: 9,
  CardRank.ten: 10,
};

final _arabicRanks = {
  CardRank.ace: RegExp('آس'),
  CardRank.two: RegExp('اثنين'),
  CardRank.three: RegExp('ثلاثات|ثلاثة'),
  CardRank.four: RegExp('أربعات|أربعة|أربعتين'),
  CardRank.five: RegExp('خمسات|خمسة|خمستين'),
  CardRank.six: RegExp('ستات|ستة|ستتين'),
  CardRank.seven: RegExp('سبعات|سبعة|سبعتين'),
  CardRank.eight: RegExp('ثماني'),
  CardRank.nine: RegExp('تسعات|تسعة|تسعتين'),
  CardRank.ten: RegExp('عشرات|عشرة|عشرتين'),
  CardRank.jack: RegExp('ولد|أولاد'),
  CardRank.queen: RegExp('ملكة|ملكات|ملكتين'),
  CardRank.king: RegExp('ملك(?!ة|ات|تين)|ملوك'),
};
