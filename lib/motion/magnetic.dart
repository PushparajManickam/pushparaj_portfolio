import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import 'paint_transform.dart';

/// Pulls [child] a few pixels toward the mouse while the pointer is over
/// it, then springs back when it leaves: a "magnetic" button.
///
/// Paint-only, so layout and the tap target never move. Driven by hover
/// events alone, so nothing ticks at rest. Touch has no hover and gets no
/// effect, and neither does reduced motion.
class Magnetic extends StatefulWidget {
  const Magnetic({
    super.key,
    required this.child,
    this.strength = 0.22,
    this.reach = 8,
  });

  final Widget child;

  /// Fraction of the pointer's distance from the centre to follow.
  final double strength;

  /// Largest pull, in logical pixels, on either axis.
  final double reach;

  /// The pull for a pointer at [local] inside a box of [size].
  static Offset pull(Offset local, Size size,
      {double strength = 0.22, double reach = 8}) {
    final d = (local - size.center(Offset.zero)) * strength;
    return Offset(d.dx.clamp(-reach, reach), d.dy.clamp(-reach, reach));
  }

  @override
  State<Magnetic> createState() => _MagneticState();
}

class _MagneticState extends State<Magnetic> {
  Offset _target = Offset.zero;

  void _hover(PointerHoverEvent e) {
    final box = context.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final next = Magnetic.pull(e.localPosition, box.size,
        strength: widget.strength, reach: widget.reach);
    if ((next - _target).distance > 0.25) setState(() => _target = next);
  }

  @override
  Widget build(BuildContext context) {
    if (Motion.reduced(context)) return widget.child;
    final leaving = _target == Offset.zero;
    return MouseRegion(
      onHover: _hover,
      onExit: (_) => setState(() => _target = Offset.zero),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: _target),
        // Follows quickly; settles home with a small overshoot.
        duration: leaving ? Motion.slow : Motion.fast,
        curve: leaving ? Curves.easeOutBack : Curves.easeOut,
        child: widget.child,
        // Always the same tree, so the child keeps its state (a button's
        // hover, focus) as the pull starts and stops.
        builder: (context, offset, child) =>
            PaintTransform.translate(offset: offset, child: child!),
      ),
    );
  }
}
