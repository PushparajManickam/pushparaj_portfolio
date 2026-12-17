import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'paint_transform.dart';

/// Builds a revealing widget from its eased progress [t] (0 → 1).
typedef RevealBuilder = Widget Function(
    BuildContext context, double t, Widget child);

/// Fades and lifts [child] into place the first time it scrolls into view.
///
/// Uses the enclosing [Scrollable]'s position rather than timers, so it costs
/// nothing once revealed. With reduced motion the child is shown immediately.
/// The child stays in the semantics tree while hidden.
///
/// Pass [builder] to choreograph the reveal yourself (staggered parts, mask
/// wipes); it receives the eased progress. Keep it paint-only — opacity and
/// [PaintTransform] — so the reveal never relayouts.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 28,
    this.duration = Motion.slow,
    this.builder,
  });

  final Widget child;

  /// Stagger before the animation starts, once visible.
  final Duration delay;

  /// Vertical distance travelled, in logical pixels.
  final double offset;

  /// Length of the reveal, after [delay].
  final Duration duration;

  /// Custom reveal; replaces the default fade-and-lift.
  final RevealBuilder? builder;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.duration + widget.delay,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds /
          (widget.duration + widget.delay).inMilliseconds,
      1,
      // Custom builders ease their own parts.
      curve: widget.builder == null ? Motion.emphasized : Curves.linear,
    ),
  );
  ScrollPosition? _position;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_controller.isAnimating || _controller.isCompleted) return;
    if (Motion.reduced(context)) {
      _detach();
      _controller.value = 1;
      return;
    }
    final position = Scrollable.maybeOf(context)?.position;
    if (position != _position) {
      _detach();
      _position = position?..addListener(_check);
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _check());
  }

  void _check() {
    if (!mounted || _controller.isAnimating || _controller.isCompleted) return;
    final box = context.findRenderObject() as RenderBox?;
    if (box == null || !box.attached || !box.hasSize) return;
    final top = box.localToGlobal(Offset.zero).dy;
    if (top + box.size.height < 0) {
      // Jumped past (a nav link, a fast fling): show it as it is, without
      // spending frames animating something nobody can see.
      _detach();
      _controller.value = 1;
    } else if (top < MediaQuery.sizeOf(context).height * 0.92) {
      _detach();
      _controller.forward();
    }
  }

  void _detach() {
    _position?.removeListener(_check);
    _position = null;
  }

  @override
  void dispose() {
    _detach();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
        animation: _progress,
        builder: (context, child) => widget.builder != null
            ? widget.builder!(context, _progress.value, child!)
            : Opacity(
                opacity: _progress.value,
                alwaysIncludeSemantics: true,
                child: PaintTransform.translate(
                  offset: Offset(0, (1 - _progress.value) * widget.offset),
                  child: child,
                ),
              ),
        child: widget.child,
      );
}

/// The part of a reveal's progress [t] between [begin] and [end], eased —
/// for staggering several pieces inside one [Reveal.builder].
double revealSegment(double t, double begin, double end) =>
    Motion.emphasized.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

/// Slides [child] up into place from behind its own bottom edge, like type
/// rising out of a slot. [t] is 0 (hidden) to 1 (in place). Paint-only; the
/// clip is dropped once the child has landed.
class MaskReveal extends StatelessWidget {
  const MaskReveal({super.key, required this.t, required this.child});

  final double t;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRect(
        clipBehavior: t < 1 ? Clip.hardEdge : Clip.none,
        child: PaintTransform.fractionalTranslate(
          fraction: Offset(0, 1 - t),
          child: child,
        ),
      );
}
