import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/playing_card.dart';
import 'package:hareeg_table/ui/core/cards/card_theme.dart';
import 'package:hareeg_table/ui/core/cards/card_theme_registry.dart';

/// Identities whose bundled face artwork is currently misaligned with the
/// (rank, suit) the game treats them as. The theme must route these through
/// the code-rendered painter instead of pointing at the broken asset.
const Set<String> _knownBadAssets = {};

void main() {
  final allIdentities = <CardIdentity>[
    for (final rank in CardRank.values)
      for (final suit in CardSuit.values) CardIdentity(rank: rank, suit: suit),
  ];

  for (final theme in CardThemeRegistry.all()) {
    group('${theme.label} (${theme.id})', () {
      test(
        'every face asset is either bypassed or names its rank and suit',
        () {
          final mismatches = <String>[];
          for (final identity in allIdentities) {
            final card = HareegCard.standard(
              rank: identity.rank,
              suit: identity.suit,
              deckIndex: 0,
            );
            final request = CardRenderRequest(
              card: card,
              variant: CardVariant.full,
              size: const Size(64, 92),
            );
            final assetPath = theme.imageAssetFor(request);

            final key =
                '${theme.id}:${identity.rank.name}:'
                '${identity.suit.name}';

            if (_knownBadAssets.contains(key)) {
              // Known-bad assets MUST be bypassed so the code-rendered
              // painter takes over and draws the correct identity.
              if (assetPath != null) {
                mismatches.add(
                  '$key is on the known-bad list - the theme must '
                  'return null so the code-rendered fallback paints the '
                  'correct identity. Got "$assetPath".',
                );
              }
              continue;
            }

            // A theme is allowed to return null for any identity (it falls
            // back to the painter). Nothing more to check.
            if (assetPath == null) continue;

            final rankSlug = identity.rank.name;
            final suitSlug = identity.suit.name;
            if (!assetPath.contains(rankSlug)) {
              mismatches.add(
                '$key returned "$assetPath" which does not contain '
                'rank slug "$rankSlug".',
              );
            }
            if (!assetPath.contains(suitSlug)) {
              mismatches.add(
                '$key returned "$assetPath" which does not contain '
                'suit slug "$suitSlug".',
              );
            }
          }
          expect(mismatches, isEmpty, reason: mismatches.join('\n'));
        },
      );
    });
  }
}
