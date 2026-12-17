import 'package:flutter/widgets.dart';

import '../theme/tokens.dart';

/// Scroll-linked progress: how far a "reading line" — a fixed height in the
/// viewport — has travelled through a box.
///
/// Pure arithmetic, so the drawing that depends on it is driven by the
/// scroll itself rather than by a ticker: it costs nothing while the page
/// rests, and scrolling back up undraws it.
abstract final class ScrollProgress {
  /// Where the reading line sits, as a fraction of the viewport height.
  static const line = 0.62;

  /// Distance in pixels from the top of a box at [top] (in viewport
  /// coordinates) down to the reading line, clamped to the box's [height].
  static double depth(double top, double height, double viewport) =>
      (viewport * line - top).clamp(0.0, height);

  /// 0 → 1 as the box's top moves from [startAt] to [endAt] (fractions of
  /// the viewport height, top = 0).
  static double between(
    double top,
    double viewport, {
    double startAt = 0.85,
    double endAt = 0.3,
  }) =>
      ((viewport * startAt - top) / (viewport * (startAt - endAt)))
          .clamp(0.0, 1.0);

  /// The top of [context]'s render box in viewport coordinates, or null
  /// before layout.
  static double? topOf(BuildContext context) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.attached || !box.hasSize) return null;
    return box.localToGlobal(Offset.zero).dy;
  }
}

/// A box whose painting follows the scroll position: [builder] is given
/// the enclosing scroll position to repaint on (null under reduced motion,
/// when everything should simply be drawn) and a function that reads the
/// box's current top in the viewport.
class ScrollLinked extends StatefulWidget {
  const ScrollLinked({super.key, required this.builder});

  final Widget Function(
    BuildContext context,
    Listenable? scroll,
    double? Function() top,
  ) builder;

  @override
  State<ScrollLinked> createState() => _ScrollLinkedState();
}

class _ScrollLinkedState extends State<ScrollLinked> {
  ScrollPosition? _position;

  /// Fires for scrolls while the box is near the viewport, and once more as
  /// it leaves so its last state is drawn. Far off screen it stays silent:
  /// handing painters the raw position made every scroll-linked box on the
  /// page repaint on every scroll frame, visible or not.
  final _near = RepaintSignal();
  bool _wasNear = true;

  /// How far outside the viewport a box still counts as near.
  static const _margin = 200.0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next =
        Motion.reduced(context) ? null : Scrollable.maybeOf(context)?.position;
    if (next != _position) {
      _position?.removeListener(_onScroll);
      _position = next?..addListener(_onScroll);
    }
  }

  void _onScroll() {
    final top = _top();
    final box = context.findRenderObject();
    final position = _position;
    if (top == null || box is! RenderBox || position == null) return;
    final near = top < position.viewportDimension + _margin &&
        top + box.size.height > -_margin;
    if (near || _wasNear) _near.ping();
    _wasNear = near;
  }

  @override
  void dispose() {
    _position?.removeListener(_onScroll);
    _near.dispose();
    super.dispose();
  }

  double? _top() => mounted ? ScrollProgress.topOf(context) : null;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _position == null ? null : _near, _top);
}

/// A [ChangeNotifier] that anyone can ping: a repaint or rebuild signal.
class RepaintSignal extends ChangeNotifier {
  void ping() => notifyListeners();
}
