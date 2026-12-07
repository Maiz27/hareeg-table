import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hareeg_table/domain/classic_hareeg/models/player_seat.dart';
import 'package:hareeg_table/ui/features/game_table/table_meld_drop_resolver.dart';

void main() {
  testWidgets('a meld clipped out of view takes no drops', (tester) async {
    // Review finding: the resolver scored melds by their unclipped rects, so
    // a side-lane meld scrolled out of its clipped lane could take a card
    // released over the table next to it, where the player can't see it.
    final registry = TableMeldDropRegistry();
    addTearDown(registry.dispose);
    final shownKey = GlobalKey();
    final hiddenKey = GlobalKey();
    await tester.pumpWidget(
      Directionality(
        textDirection: TextDirection.ltr,
        child: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 100,
            height: 100,
            child: ClipRect(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    top: 0,
                    child: SizedBox(key: shownKey, width: 80, height: 60),
                  ),
                  // Laid out below the clip, as a scrolled-away meld is.
                  Positioned(
                    left: 0,
                    top: 120,
                    child: SizedBox(key: hiddenKey, width: 80, height: 60),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    registry
      ..register(
        owner: PlayerSeat.west,
        meldIndex: 0,
        cardCount: 3,
        quarterTurns: 1,
        boxKey: shownKey,
      )
      ..register(
        owner: PlayerSeat.west,
        meldIndex: 1,
        cardCount: 3,
        quarterTurns: 1,
        boxKey: hiddenKey,
      );

    const card = Size(30, 40);
    // Over the hidden meld's laid-out spot: nothing.
    expect(registry.resolve(const Offset(20, 130) & card), isNull);
    // Over the visible meld: that meld.
    expect(registry.resolve(const Offset(20, 10) & card)?.meldIndex, 0);
  });
}
