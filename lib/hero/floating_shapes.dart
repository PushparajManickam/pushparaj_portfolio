import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';
import '../widgets/section_shell.dart';
import 'polyhedron.dart';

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
/// that follows the pointer, so facets catch the light as it moves.
///
/// Each solid is one `drawVertices` call: only faces turned toward the viewer
/// are drawn (back-face culling — the solids are convex, so those faces never
/// overlap and need no sorting), flat-shaded with Lambert diffuse plus a
/// Blinn-Phong highlight.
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

  // Scratch buffers sized for the largest solid (20 faces), reused per shape.
  static final _positions = Float32List(20 * 3 * 2);
  static final _colors = Int32List(20 * 3);
  static final _edges = Float32List(20 * 3 * 4);
  static final _rotated = Float32List(12 * 3);

  @override
  void paint(Canvas canvas, Size size) {
    final lean = animate ? motion.lean : Offset.zero;
    final t = animate ? motion.time : 0.0;
    final scrolled = animate ? scroll() : 0.0;

    // Light from the upper left, swinging toward the pointer.
    var lx = -0.45 + lean.dx * 0.7, ly = -0.65 + lean.dy * 0.7, lz = 0.65;
    final ll = math.sqrt(lx * lx + ly * ly + lz * lz);
    lx /= ll;
    ly /= ll;
    lz /= ll;
    // Blinn half-vector between the light and the viewer (0, 0, 1).
    var hx = lx, hy = ly, hz = lz + 1;
    final hl = math.sqrt(hx * hx + hy * hy + hz * hz);
    hx /= hl;
    hy /= hl;
    hz /= hl;

    final column = math.min(size.width, kContentMaxWidth);
    final gutter = size.width < 640 ? 20.0 : 40.0;
    final left = (size.width - column) / 2 + gutter;
    final width = column - gutter * 2;

    final base = dark ? Lavender.plum : Lavender.orchid;
    final lit = dark ? Lavender.brand : const Color(0xFFFBF7FF);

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
      final alpha = 0.55 + 0.4 * s.depth;

      _paintHalo(canvas, c, r, alpha);

      // Rotation: z, then x, then y; the pointer adds a slight tilt.
      final ax = s.phase + t * s.spin.$1 + lean.dy * 0.35;
      final ay = s.phase * 1.3 + t * s.spin.$2 + lean.dx * 0.35;
      final az = t * s.spin.$3;
      final cxr = math.cos(ax), sxr = math.sin(ax);
      final cyr = math.cos(ay), syr = math.sin(ay);
      final czr = math.cos(az), szr = math.sin(az);
      (double, double, double) rotate(double x, double y, double z) {
        final x1 = x * czr - y * szr, y1 = x * szr + y * czr;
        final y2 = y1 * cxr - z * sxr, z2 = y1 * sxr + z * cxr;
        return (x1 * cyr + z2 * syr, y2, -x1 * syr + z2 * cyr);
      }

      final shape = s.shape;
      final v = shape.vertices;
      final vertexCount = v.length ~/ 3;
      final focal = r * 6;
      for (var i = 0; i < vertexCount; i++) {
        final (x, y, z) = rotate(v[i * 3], v[i * 3 + 1], v[i * 3 + 2]);
        final p = focal / (focal - z * r);
        _rotated[i * 3] = c.dx + x * r * p;
        _rotated[i * 3 + 1] = c.dy + y * r * p;
        _rotated[i * 3 + 2] = z;
      }

      var tri = 0, edge = 0;
      for (var f = 0; f < shape.faceCount; f++) {
        final n = shape.normals;
        final (nx, ny, nz) = rotate(n[f * 3], n[f * 3 + 1], n[f * 3 + 2]);
        if (nz <= 0) continue; // faces away from the viewer
        final diffuse = math.max(0.0, nx * lx + ny * ly + nz * lz);
        final spec = math.pow(math.max(0.0, nx * hx + ny * hy + nz * hz), 28);
        var colour = Color.lerp(base, lit, 0.22 + 0.78 * diffuse)!;
        colour = Color.lerp(colour, Colors.white, spec * 0.55)!;
        final argb = colour.withValues(alpha: alpha).toARGB32();
        for (var k = 0; k < 3; k++) {
          final vi = shape.faces[f * 3 + k];
          _positions[tri * 2] = _rotated[vi * 3];
          _positions[tri * 2 + 1] = _rotated[vi * 3 + 1];
          _colors[tri] = argb;
          tri++;
          final vj = shape.faces[f * 3 + (k + 1) % 3];
          _edges[edge++] = _rotated[vi * 3];
          _edges[edge++] = _rotated[vi * 3 + 1];
          _edges[edge++] = _rotated[vj * 3];
          _edges[edge++] = _rotated[vj * 3 + 1];
        }
      }
      if (tri == 0) continue;
      canvas.drawVertices(
        ui.Vertices.raw(
          VertexMode.triangles,
          Float32List.sublistView(_positions, 0, tri * 2),
          colors: Int32List.sublistView(_colors, 0, tri),
        ),
        BlendMode.dst, // use the vertex colours as they are
        Paint(),
      );
      canvas.drawRawPoints(
        ui.PointMode.lines,
        Float32List.sublistView(_edges, 0, edge),
        Paint()
          ..strokeWidth = 0.8
          ..color = (dark ? Lavender.brand : Colors.white)
              .withValues(alpha: (dark ? 0.32 : 0.55) * alpha),
      );
    }
  }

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
