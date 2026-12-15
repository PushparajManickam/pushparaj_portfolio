import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'paint_transform.dart';

/// Fades and lifts [child] into place the first time it scrolls into view.
///
/// Uses the enclosing [Scrollable]'s position rather than timers, so it costs
/// nothing once revealed. With reduced motion the child is shown immediately.
/// The child stays in the semantics tree while hidden.
class Reveal extends StatefulWidget {
  const Reveal({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.offset = 28,
  });

  final Widget child;

  /// Stagger before the animation starts, once visible.
  final Duration delay;

  /// Vertical distance travelled, in logical pixels.
  final double offset;

  @override
  State<Reveal> createState() => _RevealState();
}

class _RevealState extends State<Reveal> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: Motion.slow + widget.delay,
  );
  late final Animation<double> _progress = CurvedAnimation(
    parent: _controller,
    curve: Interval(
      widget.delay.inMilliseconds / (Motion.slow + widget.delay).inMilliseconds,
      1,
      curve: Motion.emphasized,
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
    if (top < MediaQuery.sizeOf(context).height * 0.92) {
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
        builder: (context, child) => Opacity(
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
