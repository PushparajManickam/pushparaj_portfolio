import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../motion/reveal.dart';
import '../theme/tokens.dart';
import 'section_shell.dart';

/// The transition between two sections: a hairline of light that draws
/// outward from a small diamond — the logo's 45° angle — as it scrolls into
/// view. Decorative only.
class SectionSeam extends StatelessWidget {
  const SectionSeam({super.key});

  static const height = 14.0;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final dark = Theme.of(context).brightness == Brightness.dark;
    return ExcludeSemantics(
      child: ContentWidth(
        child: Reveal(
          duration: const Duration(milliseconds: 1400),
          builder: (context, t, _) => CustomPaint(
            size: const Size(double.infinity, height),
            painter: _SeamPainter(
              line: revealSegment(t, 0.15, 1),
              node: revealSegment(t, 0, 0.5),
              color: p.accent,
              strength: dark ? 0.55 : 0.4,
            ),
          ),
          child: const SizedBox.shrink(),
        ),
      ),
    );
  }
}

class _SeamPainter extends CustomPainter {
  _SeamPainter({
    required this.line,
    required this.node,
    required this.color,
    required this.strength,
  });

  /// Progress of the line growing outward, and of the diamond appearing.
  final double line, node;
  final Color color;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    if (line > 0) {
      final half = size.width / 2 * line;
      final rect =
          Rect.fromLTRB(c.dx - half, c.dy - 0.5, c.dx + half, c.dy + 0.5);
      canvas.drawRect(
        rect,
        Paint()
          ..shader = LinearGradient(colors: [
            color.withValues(alpha: 0),
            color.withValues(alpha: strength),
            color.withValues(alpha: 0),
          ]).createShader(rect),
      );
    }
    if (node > 0) {
      final s = 4.5 * node;
      canvas.save();
      canvas.translate(c.dx, c.dy);
      canvas.rotate(math.pi / 4);
      final diamond = Rect.fromCenter(center: Offset.zero, width: s, height: s);
      canvas.drawRect(
        diamond.inflate(3),
        Paint()
          ..color = color.withValues(alpha: 0.35 * node)
          ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
      );
      canvas.drawRect(diamond, Paint()..color = color.withValues(alpha: node));
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_SeamPainter old) =>
      old.line != line ||
      old.node != node ||
      old.color != color ||
      old.strength != strength;
}
