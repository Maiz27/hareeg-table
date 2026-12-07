import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../../../domain/classic_hareeg/models/player_seat.dart';
import '../../../domain/classic_hareeg/models/playing_card.dart';
import 'table_meld_drop_target.dart';

/// Resolves a dragged hand card onto the table meld it is over by geometry,
/// whatever is painted on top of that meld.
///
/// Each placed meld has its own `DragTarget`, but a drag only reaches the
/// targets in the pointer's hit-test path, and a `Stack` stops at the first
/// child that claims the point. Lanes, the hand band and the meld controls
/// overlap the lower side-lane melds and the ends of the north lane, so a
/// card held right over one of those melds never reached it. The resolver is
/// one `DragTarget` around the whole table: it only becomes the active
/// target when nothing above it takes the card, then picks the meld under
/// the dragged card from the melds' on-screen rects.
class TableMeldDropResolver extends StatefulWidget {
  /// Creates the resolver around [child].
  const TableMeldDropResolver({
    super.key,
    required this.dragCardSize,
    required this.canAccept,
    required this.onAccept,
    required this.child,
  });

  /// On-screen size of the dragged card (the drag feedback).
  final Size dragCardSize;

  /// Whether the card may land on the resolved meld target.
  final bool Function(HareegCard card, TableMeldDropTarget target) canAccept;

  /// Plays the card onto the resolved meld target.
  final void Function(HareegCard card, TableMeldDropTarget target) onAccept;

  /// The table.
  final Widget child;

  @override
  State<TableMeldDropResolver> createState() => _TableMeldDropResolverState();
}

class _TableMeldDropResolverState extends State<TableMeldDropResolver> {
  late final TableMeldDropRegistry _registry = TableMeldDropRegistry();

  @override
  void dispose() {
    _registry.dispose();
    super.dispose();
  }

  TableMeldDropTarget? _resolve(DragTargetDetails<HareegCard> details) {
    final target = _registry.resolve(details.offset & widget.dragCardSize);
    if (target == null || !widget.canAccept(details.data, target)) {
      return null;
    }
    return target;
  }

  @override
  Widget build(BuildContext context) {
    _registry.dragCardSize = widget.dragCardSize;
    return DragTarget<HareegCard>(
      // Always enter: Flutter re-asks only when the set of targets under the
      // pointer changes, so the meld is chosen on every move and on release.
      onWillAcceptWithDetails: (_) => true,
      onMove: (details) => _registry.hover.value = _resolve(details),
      onLeave: (_) => _registry.hover.value = null,
      onAcceptWithDetails: (details) {
        final target = _resolve(details);
        _registry.hover.value = null;
        if (target != null) {
          widget.onAccept(details.data, target);
        }
      },
      builder: (context, candidates, rejected) {
        return TableMeldDropScope(registry: _registry, child: widget.child);
      },
    );
  }
}

/// On-screen geometry of every placed meld, for [TableMeldDropResolver].
class TableMeldDropRegistry {
  final _entries = <(PlayerSeat, int), _MeldDropEntry>{};

  /// The meld the resolver would drop the card on right now, if any. Meld
  /// stacks light up for it like for a direct hover.
  final ValueNotifier<TableMeldDropTarget?> hover = ValueNotifier(null);

  /// On-screen size of the dragged card.
  Size dragCardSize = Size.zero;

  /// Registers (or re-registers) a meld's geometry source.
  void register({
    required PlayerSeat owner,
    required int meldIndex,
    required int cardCount,
    required int quarterTurns,
    required GlobalKey boxKey,
  }) {
    _entries[(owner, meldIndex)] = _MeldDropEntry(
      cardCount: cardCount,
      quarterTurns: quarterTurns,
      boxKey: boxKey,
    );
  }

  /// Forgets a meld, unless another widget has since claimed its slot.
  void unregister({
    required PlayerSeat owner,
    required int meldIndex,
    required GlobalKey boxKey,
  }) {
    final key = (owner, meldIndex);
    if (identical(_entries[key]?.boxKey, boxKey)) {
      _entries.remove(key);
    }
  }

  /// The meld under [cardRect]: the one containing the card's centre, else
  /// the one it overlaps most, as long as that is at least a quarter of the
  /// card. Null when the card is over no meld.
  TableMeldDropTarget? resolve(Rect cardRect) {
    final centre = cardRect.center;
    final minOverlap = cardRect.width * cardRect.height * 0.25;
    (PlayerSeat, int)? best;
    RenderBox? bestBox;
    var bestScore = 0.0;
    for (final MapEntry(:key, :value) in _entries.entries) {
      final box = value.boxKey.currentContext?.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final rect = _visibleRect(box);
      if (rect == null) continue;
      final overlap = rect.intersect(cardRect);
      final area = overlap.isEmpty
          ? 0.0
          : math.max(0.0, overlap.width) * math.max(0.0, overlap.height);
      // Containing the centre outranks any overlap.
      final score = rect.contains(centre) ? double.infinity : area;
      if (score > bestScore && (score.isInfinite || area >= minOverlap)) {
        best = key;
        bestBox = box;
        bestScore = score;
      }
    }
    if (best == null || bestBox == null) return null;
    final entry = _entries[best]!;
    final local = bestBox.globalToLocal(centre);
    return TableMeldDropTargetPlanner.targetForLocalPosition(
      owner: best.$1,
      meldIndex: best.$2,
      cardCount: entry.cardCount,
      localPosition: Offset(
        local.dx.clamp(0.0, bestBox.size.width),
        local.dy.clamp(0.0, bestBox.size.height),
      ),
      bounds: bestBox.size,
      quarterTurns: entry.quarterTurns,
    );
  }

  /// Releases the hover notifier.
  void dispose() => hover.dispose();

  /// [box]'s on-screen rect cut down to what its ancestors' clips let show,
  /// or null when nothing of it shows. A meld scrolled out of a clipped side
  /// lane keeps a rect over the neighbouring table; it must not take drops
  /// the player cannot see it take.
  static Rect? _visibleRect(RenderBox box) {
    var rect = MatrixUtils.transformRect(
      box.getTransformTo(null),
      Offset.zero & box.size,
    );
    RenderObject child = box;
    RenderObject? parent = box.parent;
    while (parent != null) {
      final clip = parent.describeApproximatePaintClip(child);
      if (clip != null) {
        rect = rect.intersect(
          MatrixUtils.transformRect(parent.getTransformTo(null), clip),
        );
        if (rect.width <= 0 || rect.height <= 0) return null;
      }
      child = parent;
      parent = parent.parent;
    }
    return rect;
  }
}

class _MeldDropEntry {
  const _MeldDropEntry({
    required this.cardCount,
    required this.quarterTurns,
    required this.boxKey,
  });

  final int cardCount;
  final int quarterTurns;
  final GlobalKey boxKey;
}

/// Gives meld stacks below a [TableMeldDropResolver] access to its registry.
class TableMeldDropScope extends InheritedWidget {
  /// Provides [registry] to [child].
  const TableMeldDropScope({
    super.key,
    required this.registry,
    required super.child,
  });

  /// The resolver's meld registry.
  final TableMeldDropRegistry registry;

  /// The nearest registry, or null outside a resolver (e.g. replay boards).
  static TableMeldDropRegistry? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<TableMeldDropScope>()
        ?.registry;
  }

  @override
  bool updateShouldNotify(TableMeldDropScope oldWidget) =>
      registry != oldWidget.registry;
}
