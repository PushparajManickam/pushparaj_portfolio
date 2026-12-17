import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../theme/tokens.dart';

/// One drawing command of the monogram, on a 100 × 100 grid.
sealed class MarkOp {
  const MarkOp(this.x, this.y);
  final double x, y;
}

class MoveOp extends MarkOp {
  const MoveOp(super.x, super.y);
}

class LineOp extends MarkOp {
  const LineOp(super.x, super.y);
}

/// Clockwise circular arc of [radius] ending at ([x], [y]).
class ArcOp extends MarkOp {
  const ArcOp(super.x, super.y, this.radius);
  final double radius;
}

/// The PM monogram, drawn as one monoline pen path: a tall stem with a closed
/// bowl forms the P; the lower stem doubles as the left leg of a small-cap M
/// whose diagonals sit at 45° — the angle of Flutter's beams. The gap between
/// the bowl and the M keeps the diagonal from reading as the leg of an R.
///
/// This is the only definition of the mark. The widget, the SVG files and the
/// PNG icons are all generated from it (`test/tool/export_brand_test.dart`).
class BrandGeometry {
  const BrandGeometry(this.ops, {this.strokeWidth = 10});

  final List<MarkOp> ops;
  final double strokeWidth;

  static const pm = BrandGeometry([
    MoveOp(30, 86), // stem foot
    LineOp(30, 14), // stem top
    LineOp(42, 14), // bowl top
    ArcOp(42, 40, 13), // bowl curve
    LineOp(30, 40), // bowl closes on the stem
    MoveOp(30, 54), // pen lifts: the M starts lower on the stem
    LineOp(50, 74), // M valley (45°)
    LineOp(70, 54), // M peak (45°)
    LineOp(70, 86), // M right leg
  ]);

  /// Optical-size variant for favicons: a heavier stroke, with a smaller bowl
  /// so the gap above the M survives at 16 px.
  static const pmBold = BrandGeometry([
    MoveOp(32, 86),
    LineOp(32, 14),
    LineOp(44, 14),
    ArcOp(44, 38, 12),
    LineOp(32, 38),
    MoveOp(32, 58),
    LineOp(50, 76),
    LineOp(68, 58),
    LineOp(68, 86),
  ], strokeWidth: 13);

  Path toPath() {
    final path = Path();
    for (final op in ops) {
      switch (op) {
        case MoveOp(:final x, :final y):
          path.moveTo(x, y);
        case LineOp(:final x, :final y):
          path.lineTo(x, y);
        case ArcOp(:final x, :final y, :final radius):
          path.arcToPoint(Offset(x, y), radius: Radius.circular(radius));
      }
    }
    return path;
  }

  /// The same path as an SVG `d` attribute.
  String toSvgPath() => [
        for (final op in ops)
          switch (op) {
            MoveOp(:final x, :final y) => 'M${_n(x)} ${_n(y)}',
            LineOp(:final x, :final y) => 'L${_n(x)} ${_n(y)}',
            ArcOp(:final x, :final y, :final radius) =>
              'A${_n(radius)} ${_n(radius)} 0 0 1 ${_n(x)} ${_n(y)}',
          }
      ].join(' ');

  static String _n(double v) =>
      v == v.roundToDouble() ? v.toInt().toString() : v.toString();
}

/// Which background the mark sits on.
enum BrandTone {
  /// Lavender tile, ink stroke — for dark backgrounds.
  onDark,

  /// Deep-lavender tile, brand-lavender stroke — for light backgrounds.
  onLight;

  static BrandTone of(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? onDark : onLight;
}

/// Colours of each variant, shared by the painter and the SVG export.
class BrandColors {
  const BrandColors({
    required this.tileStart,
    required this.tileEnd,
    required this.stroke,
    required this.shadow,
    required this.bareStart,
    required this.bareEnd,
  });

  final Color tileStart, tileEnd, stroke, shadow;

  /// Stroke gradient when the mark is drawn without its tile.
  final Color bareStart, bareEnd;

  static const onDark = BrandColors(
    tileStart: Lavender.brand,
    tileEnd: Lavender.pastel,
    stroke: Color(0xFF1C1230),
    shadow: Lavender.deep,
    bareStart: Lavender.brand,
    bareEnd: Lavender.pastel,
  );

  static const onLight = BrandColors(
    tileStart: Lavender.deep,
    tileEnd: Lavender.orchid,
    stroke: Lavender.brand,
    shadow: Lavender.ink,
    bareStart: Lavender.deep,
    bareEnd: Lavender.orchid,
  );

  static BrandColors of(BrandTone tone) =>
      tone == BrandTone.onDark ? onDark : onLight;
}

/// Paints the monogram, optionally on its rounded tile. [progress] (0..1)
/// draws the stroke on from the stem foot, for the intro animation.
class BrandMarkPainter extends CustomPainter {
  BrandMarkPainter({
    required this.tone,
    this.tile = true,
    this.progress = 1,
    this.geometry = BrandGeometry.pm,
    this.tileRadius = 26,
    this.inset = 0,
  });

  final BrandTone tone;
  final bool tile;
  final double progress;
  final BrandGeometry geometry;

  /// Corner radius of the tile, in grid units.
  final double tileRadius;

  /// Grid units of padding around the tile (maskable icons need a safe zone).
  final double inset;

  static const _grid = Rect.fromLTWH(0, 0, 100, 100);

  @override
  void paint(Canvas canvas, Size size) {
    final colors = BrandColors.of(tone);
    canvas.save();
    canvas.scale(size.width / 100, size.height / 100);

    if (tile) {
      final rrect = RRect.fromRectAndRadius(_grid, Radius.circular(tileRadius));
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [colors.tileStart, colors.tileEnd],
          ).createShader(_grid),
      );
      // Soft top sheen: reads as a lit, slightly domed surface.
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.center,
            colors: [
              Colors.white.withValues(alpha: 0.22),
              Colors.white.withValues(alpha: 0),
            ],
          ).createShader(_grid),
      );
    }

    if (inset != 0) {
      final s = (100 - inset * 2) / 100;
      canvas.translate(inset, inset);
      canvas.scale(s);
    }

    final full = geometry.toPath();
    final path = progress >= 1 ? full : _trim(full, progress);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = geometry.strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    if (tile) {
      // Depth: the stroke casts a short shadow onto the tile.
      canvas.drawPath(
        path.shift(const Offset(0, 2.5)),
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = geometry.strokeWidth
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round
          ..color = colors.shadow.withValues(alpha: 0.28)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.6),
      );
      stroke.color = colors.stroke;
    } else {
      stroke.shader = ui.Gradient.linear(
        const Offset(20, 15),
        const Offset(80, 85),
        [colors.bareStart, colors.bareEnd],
      );
    }
    canvas.drawPath(path, stroke);
    canvas.restore();
  }

  static Path _trim(Path path, double t) {
    final out = Path();
    if (t <= 0) return out;
    final metrics = path.computeMetrics().toList();
    final total = metrics.fold<double>(0, (sum, m) => sum + m.length);
    var remaining = total * t;
    for (final m in metrics) {
      if (remaining <= 0) break;
      out.addPath(m.extractPath(0, remaining.clamp(0, m.length)), Offset.zero);
      remaining -= m.length;
    }
    return out;
  }

  @override
  bool shouldRepaint(BrandMarkPainter old) =>
      old.tone != tone ||
      old.tile != tile ||
      old.progress != progress ||
      old.geometry != geometry ||
      old.tileRadius != tileRadius ||
      old.inset != inset;
}
