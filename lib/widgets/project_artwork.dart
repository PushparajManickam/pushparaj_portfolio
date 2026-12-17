import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../content/portfolio_content.dart';
import '../motion/paint_transform.dart';
import '../theme/tokens.dart';
import 'hover_card.dart';

/// Generated header art for a project, built as a small diorama: a field of
/// rings at the back, two glass plates in the middle and the project's glyph
/// on a tile in front. Inside a [HoverCard] the layers shift by depth as the
/// card tilts and a glare follows the pointer, so the art reads as a scene
/// behind the card's surface rather than a flat picture.
///
/// Decorative: excluded from semantics.
class ProjectArtwork extends StatelessWidget {
  const ProjectArtwork({super.key, required this.art, this.height = 150});

  final ProjectArt art;
  final double height;

  static const icons = {
    ProjectArt.invest: Icons.candlestick_chart_rounded,
    ProjectArt.autopay: Icons.autorenew_rounded,
    ProjectArt.wallet: Icons.account_balance_wallet_rounded,
    ProjectArt.car: Icons.directions_car_filled_rounded,
    ProjectArt.phone: Icons.phone_android_rounded,
    ProjectArt.widgets: Icons.widgets_rounded,
    ProjectArt.web: Icons.language_rounded,
  };

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final hue = [p.accent, p.accent3, p.accent2][art.index % 3];
    final scope = HoverTilt.maybeOf(context);
    final tilt = scope?.tilt ?? Offset.zero;
    final tile = height * 0.43;

    // Depth parallax: the back drifts against the tilt, the front with it.
    Widget layer(double depth, Widget child) => tilt == Offset.zero
        ? child
        : PaintTransform.translate(offset: tilt * depth, child: child);

    return ExcludeSemantics(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [hue.withValues(alpha: 0.28), p.surfaceRaised],
            ),
          ),
          child: Stack(fit: StackFit.expand, children: [
            layer(
              -5,
              CustomPaint(painter: _RingsPainter(seed: art.index, color: hue)),
            ),
            layer(
              4,
              CustomPaint(
                painter: _PlatesPainter(
                  seed: art.index,
                  color: hue,
                  surface: p.surface,
                  scale: height / 150,
                ),
              ),
            ),
            layer(
              11,
              Center(
                child: Container(
                  width: tile,
                  height: tile,
                  decoration: BoxDecoration(
                    color: p.surface.withValues(alpha: 0.88),
                    borderRadius: BorderRadius.circular(tile * 0.28),
                    border: Border.all(color: hue.withValues(alpha: 0.55)),
                    boxShadow: [
                      BoxShadow(
                        color: hue.withValues(alpha: 0.35),
                        blurRadius: 30,
                        offset: Offset(-tilt.dx * 6, 10 - tilt.dy * 6),
                      ),
                    ],
                  ),
                  child: Icon(icons[art], size: tile * 0.47, color: hue),
                ),
              ),
            ),
            if (scope?.hovered ?? false)
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(
                      center: Alignment(tilt.dx, tilt.dy),
                      radius: 0.9,
                      colors: [
                        Colors.white.withValues(alpha: 0.12),
                        Colors.white.withValues(alpha: 0),
                      ],
                    ),
                  ),
                ),
              ),
          ]),
        ),
      ),
    );
  }
}

/// Concentric rings with a few nodes on them, deterministic per project.
class _RingsPainter extends CustomPainter {
  _RingsPainter({required this.seed, required this.color});
  final int seed;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rnd = math.Random(seed * 7919);
    final c = size.center(Offset.zero);
    final step = size.height * 0.17;
    for (var i = 1; i <= 4; i++) {
      canvas.drawCircle(
        c,
        size.height * 0.2 + i * step,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withValues(alpha: 0.22 - i * 0.04),
      );
    }
    for (var i = 0; i < 6; i++) {
      final ring = size.height * 0.2 + (1 + rnd.nextInt(4)) * step;
      final a = rnd.nextDouble() * math.pi * 2;
      canvas.drawCircle(
        c + Offset(math.cos(a) * ring, math.sin(a) * ring),
        2.5,
        Paint()..color = color.withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(_RingsPainter old) =>
      old.seed != seed || old.color != color;
}

/// Two translucent glass plates behind the tile, turned slightly in depth,
/// so the tile stands in front of something.
class _PlatesPainter extends CustomPainter {
  _PlatesPainter({
    required this.seed,
    required this.color,
    required this.surface,
    required this.scale,
  });
  final int seed;
  final Color color, surface;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final flip = seed.isEven ? 1.0 : -1.0;
    for (final (dx, dy, angle, w, h) in [
      (-58.0 * flip, 10.0, -0.16 * flip, 104.0, 66.0),
      (54.0 * flip, -12.0, 0.12 * flip, 90.0, 58.0),
    ]) {
      canvas.save();
      canvas.translate(c.dx + dx * scale, c.dy + dy * scale);
      canvas.rotate(angle);
      final rect = Rect.fromCenter(
          center: Offset.zero, width: w * scale, height: h * scale);
      final rrect = RRect.fromRectAndRadius(rect, Radius.circular(12 * scale));
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              color.withValues(alpha: 0.2),
              surface.withValues(alpha: 0.08),
            ],
          ).createShader(rect),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1
          ..color = color.withValues(alpha: 0.35),
      );
      // A couple of "content" lines on each plate.
      final line = Paint()
        ..strokeWidth = 3 * scale
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.28);
      for (var i = 0; i < 2; i++) {
        final y = rect.top + rect.height * (0.38 + i * 0.24);
        canvas.drawLine(Offset(rect.left + 14 * scale, y),
            Offset(rect.left + rect.width * (0.75 - i * 0.25), y), line);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PlatesPainter old) =>
      old.seed != seed ||
      old.color != color ||
      old.surface != surface ||
      old.scale != scale;
}
