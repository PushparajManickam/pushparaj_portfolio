import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/section_shell.dart';
import 'polyhedron.dart';
import 'solid_renderer.dart';

/// Shared, time-driven motion state of the hero: a clock and the pointer
/// "lean" (-1..1 on both axes, smoothed). One ticker drives it; the floating
/// shapes, the parallax layers and the extruded name all read it.
class HeroMotion extends ChangeNotifier {
  double time = 0;
  Offset lean = Offset.zero;

  void tick(double dt, Offset target) {
    time += dt;
    lean = Offset.lerp(lean, target, 1 - math.exp(-dt * 4))!;
    notifyListeners();
  }
}

/// One floating solid, placed relative to the hero's content column so it
/// sits in the gaps around the copy at every width.
class FloatingShape {
  const FloatingShape({
    required this.shape,
    required this.x,
    required this.y,
    required this.radius,
    required this.depth,
    required this.spin,
    this.phase = 0,
  });

  final Polyhedron shape;

  /// Horizontal anchor as a fraction of the content column (may fall in the
  /// side margins: below 0 or above 1), and vertical anchor in pixels.
  final double x, y;
  final double radius;

  /// 0 = far (small parallax, faint) … 1 = near (large parallax, solid).
  final double depth;

  /// Rotation rates around x, y and z, radians per second.
  final (double, double, double) spin;
  final double phase;

  /// The arrangement for a window size. The lists are cached, so the painter
  /// only repaints on a rebuild when the layout actually changes.
  static List<FloatingShape> layoutFor(WindowSize window) => switch (window) {
        WindowSize.expanded => _expanded,
        WindowSize.medium => _medium,
        WindowSize.compact => _compact,
      };

  static final _expanded = [
    FloatingShape(
        shape: Polyhedron.crystal,
        x: -0.06,
        y: 260,
        radius: 26,
        depth: 0.35,
        spin: (0.05, 0.45, 0.04),
        phase: 1.1),
    FloatingShape(
        shape: Polyhedron.icosahedron,
        x: 0.49,
        y: 150,
        radius: 30,
        depth: 0.55,
        spin: (0.21, 0.33, 0.07)),
    FloatingShape(
        shape: Polyhedron.tetrahedron,
        x: -0.07,
        y: 610,
        radius: 15,
        depth: 0.25,
        spin: (0.4, 0.3, 0.2),
        phase: 2.3),
    FloatingShape(
        shape: Polyhedron.octahedron,
        x: 1.03,
        y: 690,
        radius: 24,
        depth: 0.9,
        spin: (0.3, 0.22, 0.12),
        phase: 0.6),
  ];

  static final _medium = [
    FloatingShape(
        shape: Polyhedron.crystal,
        x: 0.9,
        y: 130,
        radius: 18,
        depth: 0.35,
        spin: (0.05, 0.45, 0.04)),
    FloatingShape(
        shape: Polyhedron.icosahedron,
        x: 0.08,
        y: 170,
        radius: 24,
        depth: 0.55,
        spin: (0.21, 0.33, 0.07)),
    FloatingShape(
        shape: Polyhedron.tetrahedron,
        x: 0.1,
        y: 420,
        radius: 12,
        depth: 0.25,
        spin: (0.4, 0.3, 0.2)),
    FloatingShape(
        shape: Polyhedron.octahedron,
        x: 0.92,
        y: 380,
        radius: 20,
        depth: 0.9,
        spin: (0.3, 0.22, 0.12)),
  ];

  static final _compact = [
    FloatingShape(
        shape: Polyhedron.crystal,
        x: 0.04,
        y: 150,
        radius: 12,
        depth: 0.4,
        spin: (0.05, 0.45, 0.04)),
    FloatingShape(
        shape: Polyhedron.icosahedron,
        x: 0.93,
        y: 100,
        radius: 14,
        depth: 0.6,
        spin: (0.21, 0.33, 0.07)),
  ];
}

/// Lit, low-poly lavender solids floating around the hero copy. They turn
/// slowly, bob, lean with the pointer by depth, and are lit from a direction
/// that follows the pointer, so facets catch the light as it moves. Each is
/// drawn by [paintSolid].
class FloatingShapesPainter extends CustomPainter {
  FloatingShapesPainter({
    required this.motion,
    required this.shapes,
    required this.palette,
    required this.dark,
    required this.scroll,
    required this.animate,
    super.repaint,
  });

  final HeroMotion motion;
  final List<FloatingShape> shapes;
  final PortfolioPalette palette;
  final bool dark;

  /// Scroll offset of the page, for depth parallax.
  final double Function() scroll;

  /// False under reduced motion: shapes hold still, with no parallax.
  final bool animate;

  @override
  void paint(Canvas canvas, Size size) {
    final lean = animate ? motion.lean : Offset.zero;
    final t = animate ? motion.time : 0.0;
    final scrolled = animate ? scroll() : 0.0;

    // Light from the upper left, swinging toward the pointer.
    final light =
        SolidLight(-0.45 + lean.dx * 0.7, -0.65 + lean.dy * 0.7, 0.65);

    final column = math.min(size.width, kContentMaxWidth);
    final gutter = size.width < 640 ? 20.0 : 40.0;
    final left = (size.width - column) / 2 + gutter;
    final width = column - gutter * 2;

    for (final s in shapes) {
      final r = s.radius;
      final bob = math.sin(t * 0.9 + s.phase * 2) * r * 0.18;
      var cx = left + s.x * width + lean.dx * (10 + 38 * s.depth);
      cx = cx.clamp(r * 1.6, size.width - r * 1.6);
      final cy = s.y +
          bob +
          lean.dy * (8 + 26 * s.depth) -
          scrolled * (s.depth - 0.5) * 0.5;
      final c = Offset(cx, cy);
      // Shapes anchored in a side margin need room there; on windows where
      // the copy runs nearly edge to edge they fade out rather than drift
      // over the text.
      var room = double.infinity;
      if (s.x < 0) room = left;
      if (s.x > 1) room = size.width - (left + width);
      final fit = ((room - r * 2 - 16) / r).clamp(0.0, 1.0);
      if (fit == 0) continue;
      final alpha = (0.55 + 0.4 * s.depth) * fit;

      _paintHalo(canvas, c, r, alpha);
      // The pointer adds a slight tilt on top of the steady spin.
      paintSolid(
        canvas,
        s.shape,
        c: c,
        radius: r,
        ax: s.phase + t * s.spin.$1 + lean.dy * 0.35,
        ay: s.phase * 1.3 + t * s.spin.$2 + lean.dx * 0.35,
        az: t * s.spin.$3,
        light: light,
        style: solidStyle(dark, alpha: alpha),
      );
    }
  }

  /// The lavender material shared by every solid on the page.
  static SolidStyle solidStyle(bool dark, {double alpha = 1}) => SolidStyle(
        base: dark ? Lavender.plum : Lavender.orchid,
        lit: dark ? Lavender.brand : const Color(0xFFFBF7FF),
        edge: (dark ? Lavender.brand : Colors.white)
            .withValues(alpha: (dark ? 0.32 : 0.55) * alpha),
        alpha: alpha,
      );

  /// A soft lavender light around the solid, and a faint shadow beneath.
  void _paintHalo(Canvas canvas, Offset c, double r, double alpha) {
    final glow = r * 2.4;
    canvas.drawCircle(
      c,
      glow,
      Paint()
        ..shader = ui.Gradient.radial(c, glow, [
          palette.accent.withValues(alpha: (dark ? 0.16 : 0.12) * alpha),
          palette.accent.withValues(alpha: 0),
        ]),
    );
    final shadow = Rect.fromCenter(
        center: c.translate(0, r * 1.75), width: r * 1.8, height: r * 0.4);
    canvas.drawOval(
      shadow,
      Paint()
        ..color = (dark ? Colors.black : Lavender.deep)
            .withValues(alpha: (dark ? 0.35 : 0.12) * alpha)
        ..maskFilter = MaskFilter.blur(BlurStyle.normal, r * 0.25),
    );
  }

  @override
  bool shouldRepaint(FloatingShapesPainter old) =>
      old.motion != motion ||
      old.shapes != shapes ||
      old.palette != palette ||
      old.dark != dark ||
      old.animate != animate;
}
