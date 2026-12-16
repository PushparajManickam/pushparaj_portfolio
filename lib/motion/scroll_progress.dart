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

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _position =
        Motion.reduced(context) ? null : Scrollable.maybeOf(context)?.position;
  }

  double? _top() => mounted ? ScrollProgress.topOf(context) : null;

  @override
  Widget build(BuildContext context) =>
      widget.builder(context, _position, _top);
}
