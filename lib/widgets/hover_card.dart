import 'package:flutter/material.dart';

import '../motion/paint_transform.dart';
import '../theme/tokens.dart';

/// Surface card that tilts in 3D toward the pointer, lifts, and follows the
/// pointer with a soft accent glow. Touch and reduced-motion users get a
/// static card with a hover border only.
class HoverCard extends StatefulWidget {
  const HoverCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(28),
    this.maxTilt = 0.07,
  });

  final Widget child;
  final EdgeInsets padding;

  /// Maximum rotation in radians.
  final double maxTilt;

  @override
  State<HoverCard> createState() => _HoverCardState();
}

class _HoverCardState extends State<HoverCard> {
  /// Pointer position in the card, normalised to -1..1; null when outside.
  Offset? _pointer;

  void _track(PointerEvent event) {
    final size = context.size;
    if (size == null || size.isEmpty) return;
    setState(() => _pointer = Offset(
          (event.localPosition.dx / size.width * 2 - 1).clamp(-1.0, 1.0),
          (event.localPosition.dy / size.height * 2 - 1).clamp(-1.0, 1.0),
        ));
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final animate = !Motion.reduced(context);
    final hovered = _pointer != null;
    final pointer = animate ? (_pointer ?? Offset.zero) : Offset.zero;

    final card = AnimatedContainer(
      duration: Motion.medium,
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(Radii.lg),
        border: Border.all(
          color: hovered ? p.accent.withValues(alpha: 0.55) : p.border,
        ),
        boxShadow: [
          BoxShadow(
            color: (hovered ? p.accent : Colors.black)
                .withValues(alpha: hovered ? 0.16 : 0.05),
            blurRadius: hovered ? 40 : 20,
            offset: Offset(0, hovered ? 18 : 8),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(Radii.lg),
        child: Stack(children: [
          if (hovered && animate)
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(pointer.dx, pointer.dy),
                      radius: 0.9,
                      colors: [
                        p.accent.withValues(alpha: 0.12),
                        p.accent.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          Padding(padding: widget.padding, child: widget.child),
        ]),
      ),
    );

    return MouseRegion(
      onEnter: _track,
      onHover: _track,
      onExit: (_) => setState(() => _pointer = null),
      child: TweenAnimationBuilder<Offset>(
        tween: Tween(end: pointer),
        duration: Motion.medium,
        curve: Curves.easeOut,
        builder: (context, tilt, child) => HoverTilt(
          tilt: tilt,
          hovered: hovered && animate,
          child: PaintTransform(
            // At rest the card is flat: pass a true identity so PaintTransform
            // refreshes semantics. Otherwise perspective + lift, then rotate
            // toward the pointer.
            transform: tilt == Offset.zero && !(hovered && animate)
                ? Matrix4.identity()
                : (Matrix4.identity()
                  ..setEntry(3, 2, 0.0011)
                  ..setEntry(1, 3, hovered && animate ? -4 : 0)
                  ..rotateX(-tilt.dy * widget.maxTilt)
                  ..rotateY(tilt.dx * widget.maxTilt)),
            child: child,
          ),
        ),
        child: card,
      ),
    );
  }
}

/// The eased tilt of the enclosing [HoverCard], for content that adds its
/// own depth — layers that shift by different amounts, a glare that tracks
/// the pointer. Zero when not hovered or under reduced motion.
class HoverTilt extends InheritedWidget {
  const HoverTilt({
    super.key,
    required this.tilt,
    required this.hovered,
    required super.child,
  });

  /// Pointer position over the card, -1..1 on both axes, eased.
  final Offset tilt;
  final bool hovered;

  static HoverTilt? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<HoverTilt>();

  @override
  bool updateShouldNotify(HoverTilt old) =>
      old.tilt != tilt || old.hovered != hovered;
}
